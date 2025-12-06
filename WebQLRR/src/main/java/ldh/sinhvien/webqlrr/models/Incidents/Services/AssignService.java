// src/main/java/.../Incidents/Services/AssignService.java
package ldh.sinhvien.webqlrr.models.Incidents.Services;

import ldh.sinhvien.webqlrr.models.Incidents.Dtos.AssignRequest;
import ldh.sinhvien.webqlrr.models.Incidents.Dtos.AssignmentDto;
import ldh.sinhvien.webqlrr.models.Incidents.Entities.Assignment;
import ldh.sinhvien.webqlrr.models.Incidents.Entities.Incident;
import ldh.sinhvien.webqlrr.models.Incidents.Entities.IncidentLog;
import ldh.sinhvien.webqlrr.models.Incidents.IncidentStatus;
import ldh.sinhvien.webqlrr.models.Incidents.Repositories.*;
import ldh.sinhvien.webqlrr.models.Incidents.Entities.User;
import org.springframework.messaging.simp.SimpMessagingTemplate;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.time.LocalDateTime;
import java.util.HashMap;
import java.util.List;
import java.util.Map;

@Service
public class AssignService {

    private final IncidentRepository incidentRepo;
    private final UserRepository userRepo;
    private final AssignmentRepository assignmentRepo;
    private final IncidentLogRepository logRepo;
    private final IncidentAlertService alertService;
    private final NotificationService notificationService;
    private final SimpMessagingTemplate broker;
    private final DepartmentRepository departmentRepo;


    public AssignService(IncidentRepository incidentRepo,
                         UserRepository userRepo,
                         AssignmentRepository assignmentRepo,
                         IncidentLogRepository logRepo,
                         IncidentAlertService alertService,
                         NotificationService notificationService,
                         SimpMessagingTemplate broker, DepartmentRepository departmentRepo) {
        this.incidentRepo = incidentRepo;
        this.userRepo = userRepo;
        this.assignmentRepo = assignmentRepo;
        this.logRepo = logRepo;
        this.alertService = alertService;
        this.notificationService = notificationService;
        this.broker = broker;
        this.departmentRepo = departmentRepo;
    }

    // 🔹 PHÂN CÔNG NGƯỜI XỬ LÝ
    // 🔹 MULTI ASSIGN - không deactivate nữa
    @Transactional
    public void assign(Long incidentId, Long assignedById, AssignRequest req) {

        Incident incident = incidentRepo.findById(incidentId)
                .orElseThrow(() -> new RuntimeException("Incident not found"));

        // Danh sách nhiều assignee
        List<Long> ids = req.getAssigneeIds();
        if (ids == null || ids.isEmpty()) {
            throw new RuntimeException("Thiếu người xử lý");
        }

        User assignedBy = userRepo.findById(assignedById)
                .orElseThrow();

        for (Long uid : ids) {

            User assignee = userRepo.findById(uid)
                    .orElseThrow(() -> new RuntimeException("Assignee not found"));

            // 🔥 THÊM KIỂM TRA NGAY ĐÂY
            boolean exists = assignmentRepo
                    .existsByIncident_IdAndAssignee_IdAndActiveTrue(incidentId, uid);

            if (exists) {
                throw new RuntimeException("Người " + assignee.getFullName() + " đã được phân công xử lý sự cố này");
            }

            if (assignee.getDepartment() == null) {
                throw new RuntimeException("Người xử lý chưa thuộc phòng ban nào");
            }

            Assignment a = new Assignment();
            a.setIncident(incident);
            a.setAssignee(assignee);
            a.setAssignedBy(assignedBy);
            a.setDepartment(assignee.getDepartment());
            a.setActive(true);

            if (req.getNote() != null) a.setNote(req.getNote());
            if (req.getDueAtAsLocalDateTime() != null)
                a.setDueAt(req.getDueAtAsLocalDateTime());

            assignmentRepo.save(a);

            notificationService.notifyAssignedToOperator(a);
            // 🛰️ Realtime gửi cho người xử lý
            Map<String, Object> payload = new HashMap<>();
            payload.put("type", "ASSIGNED_TO_OPERATOR");

            Map<String, Object> data = new HashMap<>();
            data.put("assignmentId", a.getId());
            data.put("dueAt", a.getDueAt());
            data.put("incident", Map.of(
                    "id", incident.getId(),
                    "code", incident.getIncidentCode(),
                    "title", incident.getTitle(),
                    "status", incident.getStatus().name()
            ));

            payload.put("data", data);

            broker.convertAndSend("/topic/users/" + assignee.getId() + "/tasks", payload);
        }

        // Trạng thái
        incident.setStatus(IncidentStatus.AWAITING_ACCEPTANCE);
        incidentRepo.save(incident);

        // Log
        IncidentLog log = new IncidentLog();
        log.setIncident(incident);
        log.setActor(assignedBy);
        log.setAction("ASSIGNED_MULTI");
        log.setOldStatus("ASSIGNED_TO_DEPT");
        log.setNewStatus("AWAITING_ACCEPTANCE");
        log.setNote("Phân công cho " + ids.size() + " người");
        logRepo.save(log);
    }

    // 🔹 NGƯỜI XỬ LÝ NHẬN VIỆC
    @Transactional
    public void accept(Long incidentId, Long currentUserId) {
        var asg = assignmentRepo
                .findFirstByIncident_IdAndAssignee_IdAndActiveTrueOrderByIdDesc(incidentId, currentUserId)
                .orElseThrow(() -> new RuntimeException("Không tìm thấy nhiệm vụ đang phân công cho bạn"));

        var incident = asg.getIncident();
        var actor = userRepo.findById(currentUserId)
                .orElseThrow(() -> new RuntimeException("Không tìm thấy người dùng"));

        String oldStatus = incident.getStatus().name();
        if (incident.getStatus() == IncidentStatus.IN_PROGRESS) return;

        asg.setAcknowledgedAt(LocalDateTime.now());
        assignmentRepo.save(asg);

        incident.setStatus(IncidentStatus.IN_PROGRESS);
        incidentRepo.save(incident);

        IncidentLog log = new IncidentLog();
        log.setIncident(incident);
        log.setActor(actor);
        log.setAction("ACCEPT_ASSIGNMENT");
        log.setOldStatus(oldStatus);
        log.setNewStatus(IncidentStatus.IN_PROGRESS.name());
        log.setNote("Người xử lý đã nhận việc");
        logRepo.save(log);

        alertService.clearUnackAlertsForIncident(incident.getId());

        notificationService.notifyIncidentUpdated(incident, IncidentStatus.IN_PROGRESS, actor);

        // 🛰️ Realtime cập nhật cho chính người xử lý
        Map<String, Object> payload = new HashMap<>();
        payload.put("type", "TASK_ACCEPTED");
        Map<String, Object> data = new HashMap<>();
        data.put("incidentId", incident.getId());
        data.put("status", "IN_PROGRESS");
        payload.put("data", data);

        broker.convertAndSend("/topic/users/" + currentUserId + "/tasks", payload);
    }

    // 🔹 LẤY NHIỆM VỤ MỚI NHẤT CỦA CÁC SỰ CỐ
    public Map<Long, AssignmentDto> getLatestActiveAssignments(List<Long> incidentIds) {
        Map<Long, AssignmentDto> result = new HashMap<>();
        for (Long id : incidentIds) {
            assignmentRepo.findFirstByIncident_IdAndActiveTrueOrderByIdDesc(id).ifPresent(a -> {
                AssignmentDto dto = new AssignmentDto();
                dto.setId(a.getId());

                var in = new AssignmentDto.IncidentDto();
                in.setId(a.getIncident().getId());
                in.setCode(a.getIncident().getIncidentCode());
                in.setTitle(a.getIncident().getTitle());
                in.setStatus(a.getIncident().getStatus().name());
                dto.setIncident(in);

                dto.setNote(a.getNote());
                dto.setDueAt(a.getDueAt() != null ? a.getDueAt().toString() : null);
                dto.setAcknowledgedAt(a.getAcknowledgedAt() != null ? a.getAcknowledgedAt().toString() : null);

                result.put(id, dto);
            });
        }
        return result;
    }
}
