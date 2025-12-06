package ldh.sinhvien.webqlrr.models.Incidents.Services;

import ldh.sinhvien.webqlrr.models.Incidents.Entities.*;
import ldh.sinhvien.webqlrr.models.Incidents.IncidentStatus;
import ldh.sinhvien.webqlrr.models.Incidents.Repositories.DepartmentAssignmentRepository;
import ldh.sinhvien.webqlrr.models.Incidents.Entities.User;
import ldh.sinhvien.webqlrr.models.Incidents.Repositories.UserRepository;
import ldh.sinhvien.webqlrr.models.Incidents.Repositories.IncidentRepository;
import ldh.sinhvien.webqlrr.models.Incidents.Repositories.DepartmentRepository;
import ldh.sinhvien.webqlrr.models.Incidents.Repositories.IncidentLogRepository;
import ldh.sinhvien.webqlrr.models.Incidents.Dtos.AssignMultiDepartmentRequest;
import org.springframework.messaging.simp.SimpMessagingTemplate;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.util.ArrayList;
import java.util.HashMap;
import java.util.List;
import java.util.Map;

@Service
public class DepartmentAssignmentService {

    private final DepartmentAssignmentRepository repo;
    private final IncidentRepository incidentRepo;
    private final DepartmentRepository deptRepo;
    private final UserRepository userRepo;
    private final IncidentLogRepository logRepo;
    private final NotificationService notificationService;

    private final SimpMessagingTemplate broker;


    public DepartmentAssignmentService(
            DepartmentAssignmentRepository repo,
            IncidentRepository incidentRepo,
            DepartmentRepository deptRepo,
            UserRepository userRepo,
            IncidentLogRepository logRepo,
            NotificationService notificationService,
            SimpMessagingTemplate broker
    ) {
        this.repo = repo;
        this.incidentRepo = incidentRepo;
        this.deptRepo = deptRepo;
        this.userRepo = userRepo;
        this.logRepo = logRepo;
        this.notificationService = notificationService;
        this.broker = broker;
    }

    @Transactional
    public DepartmentAssignment assignToDepartment(Long incidentId, Long departmentId, Long userId, String note) {
        Incident inc = incidentRepo.findById(incidentId)
                .orElseThrow(() -> new RuntimeException("Không tìm thấy sự cố"));
        Department dept = deptRepo.findById(departmentId)
                .orElseThrow(() -> new RuntimeException("Không tìm thấy bộ phận"));
        User assigner = userRepo.findById(userId)
                .orElseThrow(() -> new RuntimeException("Không tìm thấy người dùng"));

        DepartmentAssignment da = new DepartmentAssignment();
        da.setIncident(inc);
        da.setDepartment(dept);
        da.setAssignedBy(assigner);
        da.setNote(note);

        repo.save(da);
        String oldStatus = inc.getStatus().name();
        // cập nhật trạng thái sự cố
        inc.setStatus(IncidentStatus.ASSIGNED_TO_DEPT);
        incidentRepo.save(inc);

        // ghi log
        IncidentLog log = new IncidentLog();
        log.setIncident(inc);
        log.setActor(assigner);
        log.setAction("ASSIGN_TO_DEPARTMENT");
        log.setOldStatus(oldStatus);
        log.setNewStatus(IncidentStatus.ASSIGNED_TO_DEPT.name());
        log.setNote("Giao cho bộ phận: " + dept.getName());
        logRepo.save(log);
        notificationService.notifyAssignedToDepartment(da);

        // 🔔 Realtime cho bộ phận qua topic riêng của phòng ban
        var payload = Map.of(
                "type", "INCIDENT_ASSIGNED_TO_DEPT",
                "data", Map.of(
                        "incidentId",   inc.getId(),
                        "incidentCode", inc.getIncidentCode(),
                        "title",        inc.getTitle(),
                        "severity",     inc.getSeverity().name(),
                        "status",       inc.getStatus().name(),
                        "departmentId", dept.getId(),
                        "department",   dept.getName(),
                        "assignedAt",   da.getAssignedAt()
                )
        );
        // mọi client thuộc phòng ban này chỉ cần subscribe: /topic/departments/{deptId}/assignments
        broker.convertAndSend("/topic/departments/" + dept.getId() + "/assignments", payload);

        // (tuỳ chọn) phát lên topic chung để màn quản lý cũng update ngay
        broker.convertAndSend("/topic/incidents", payload);

        return da;

    }

    // 🔹 Phân công cho NHIỀU phòng ban cùng lúc
    @Transactional
    public List<DepartmentAssignment> assignToMultipleDepartments(AssignMultiDepartmentRequest req) {
        Incident inc = incidentRepo.findById(req.getIncidentId())
                .orElseThrow(() -> new RuntimeException("Không tìm thấy sự cố #" + req.getIncidentId()));
        User assigner = userRepo.findById(req.getUserId())
                .orElseThrow(() -> new RuntimeException("Không tìm thấy người giao việc"));

        List<DepartmentAssignment> results = new ArrayList<>();
        String oldStatus = inc.getStatus().name();

        for (Long deptId : req.getDepartmentIds()) {
            Department dept = deptRepo.findById(deptId)
                    .orElseThrow(() -> new RuntimeException("Không tìm thấy bộ phận #" + deptId));

            DepartmentAssignment da = new DepartmentAssignment();
            da.setIncident(inc);
            da.setDepartment(dept);
            da.setAssignedBy(assigner);
            da.setNote(req.getNote());
            repo.save(da);
            results.add(da);

            // gửi realtime riêng cho từng phòng ban
            sendRealtimeForDepartment(inc, dept, da);

            // gửi thông báo riêng
            notificationService.notifyAssignedToDepartment(da);
        }

        // cập nhật trạng thái sự cố
        inc.setStatus(IncidentStatus.ASSIGNED_TO_DEPT);
        incidentRepo.save(inc);

        // ghi log tổng hợp
        IncidentLog log = new IncidentLog();
        log.setIncident(inc);
        log.setActor(assigner);
        log.setAction("ASSIGN_TO_MULTI_DEPARTMENT");
        log.setOldStatus(oldStatus);
        log.setNewStatus(IncidentStatus.ASSIGNED_TO_DEPT.name());
        log.setNote("Giao cho " + req.getDepartmentIds().size() + " bộ phận xử lý");
        logRepo.save(log);

        // realtime tổng cho dashboard
        var summaryPayload = Map.of(
                "type", "INCIDENT_MULTI_ASSIGN",
                "data", Map.of(
                        "incidentId", inc.getId(),
                        "incidentCode", inc.getIncidentCode(),
                        "title", inc.getTitle(),
                        "departmentsCount", req.getDepartmentIds().size(),
                        "status", inc.getStatus().name()
                )
        );
        broker.convertAndSend("/topic/incidents", summaryPayload);

        return results;
    }

    // 🔸 Gửi realtime tới phòng ban (dùng lại ở 2 hàm trên)
    private void sendRealtimeForDepartment(Incident inc, Department dept, DepartmentAssignment da) {
        var payload = Map.of(
                "type", "INCIDENT_ASSIGNED_TO_DEPT",
                "data", Map.of(
                        "incidentId", inc.getId(),
                        "incidentCode", inc.getIncidentCode(),
                        "title", inc.getTitle(),
                        "severity", inc.getSeverity().name(),
                        "status", inc.getStatus().name(),
                        "departmentId", dept.getId(),
                        "department", dept.getName(),
                        "assignedAt", da.getAssignedAt()
                )
        );
        // topic riêng cho phòng ban
        broker.convertAndSend("/topic/departments/" + dept.getId() + "/assignments", payload);
    }

    // 🟢 Lấy tất cả phân công
    public List<DepartmentAssignment> getAllAssignments() {
        return repo.findAll();
    }

    // 🟢 Lấy danh sách phân công theo phòng ban
    public List<DepartmentAssignment> getAssignmentsByDepartment(Long deptId) {
        return repo.findByDepartment_Id(deptId);
    }
    public Map<Long, List<Map<String, Object>>> getAssignmentsByIncidentIds(List<Long> incidentIds) {
        Map<Long, List<Map<String, Object>>> result = new HashMap<>();

        for (Long id : incidentIds) {
            List<DepartmentAssignment> assignments = repo.findByIncident_IdOrderByAssignedAtDesc(id);

            List<Map<String, Object>> list = new ArrayList<>();
            for (DepartmentAssignment a : assignments) {
                Map<String, Object> m = new HashMap<>();
                m.put("incidentId", id);
                m.put("departmentId", a.getDepartment().getId());
                m.put("departmentName", a.getDepartment().getName());
                m.put("assignedAt", a.getAssignedAt());
                list.add(m);
            }

            result.put(id, list); // luôn put cả khi trống (để FE nhận map key đầy đủ)
        }

        return result;
    }

}
