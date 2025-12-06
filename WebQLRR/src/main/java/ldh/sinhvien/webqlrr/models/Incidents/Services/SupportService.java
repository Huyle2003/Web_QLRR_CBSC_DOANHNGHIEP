package ldh.sinhvien.webqlrr.models.Incidents.Services;

import jakarta.transaction.Transactional;
import ldh.sinhvien.webqlrr.models.Incidents.Entities.SupportRequest;
import ldh.sinhvien.webqlrr.models.Incidents.Dtos.SupportRequestListDto;
import ldh.sinhvien.webqlrr.models.Incidents.Entities.Department;
import ldh.sinhvien.webqlrr.models.Incidents.Entities.Incident;
import ldh.sinhvien.webqlrr.models.Incidents.Entities.User;
import ldh.sinhvien.webqlrr.models.Incidents.Repositories.IncidentRepository;
import ldh.sinhvien.webqlrr.models.Incidents.Repositories.SupportRequestRepository;
import ldh.sinhvien.webqlrr.models.Incidents.SupportStatus;
import org.springframework.messaging.simp.SimpMessagingTemplate;
import org.springframework.stereotype.Service;

import java.time.LocalDateTime;
import java.util.List;
import java.util.Map;
@Service

public class SupportService {

    private final SimpMessagingTemplate broker;
    private final IncidentRepository incidentRepo;
    private final SupportRequestRepository supportRepo;
    private final IncidentLogService logService;
    public SupportService(SimpMessagingTemplate broker,
                          IncidentRepository incidentRepo,
                          SupportRequestRepository supportRepo,
                          IncidentLogService logService) {
        this.broker = broker;
        this.incidentRepo = incidentRepo;
        this.supportRepo = supportRepo;
        this.logService = logService;
    }
    @Transactional
    public void createSupportRequest(Long incidentId, User requester, String message) {

        Incident incident = incidentRepo.findById(incidentId)
                .orElseThrow(() -> new RuntimeException("Incident not found"));

        Department dept = requester.getDepartment();
        if (dept == null)
            throw new RuntimeException("Bạn không thuộc phòng ban nào");

        SupportRequest sr = new SupportRequest();
        sr.setIncident(incident);
        sr.setRequestedBy(requester);
        sr.setDepartment(dept);
        sr.setMessage(message);
        sr.setStatus(SupportStatus.PENDING);

        supportRepo.save(sr);

        // ghi log
        logService.addLog(incident,
                requester,
                "SUPPORT_REQUEST",
                "IN_PROGRESS",
                incident.getStatus().name(),
                "Yêu cầu hỗ trợ: " + message
        );

        // realtime manager
        broker.convertAndSend("/topic/support/manager",
                Map.of(
                        "type", "NEW_SUPPORT_REQUEST",
                        "incidentId", incident.getId(),
                        "incidentCode", incident.getIncidentCode(),
                        "message", message
                )
        );




    }

    public List<SupportRequestListDto> getAllPendingRequests() {

        return supportRepo.findByStatusOrderByCreatedAtDesc(SupportStatus.PENDING)
                .stream()
                .map(sr -> {
                    SupportRequestListDto dto = new SupportRequestListDto();
                    dto.setId(sr.getId());
                    dto.setIncidentId(sr.getIncident().getId());
                    dto.setIncidentCode(sr.getIncident().getIncidentCode());
                    dto.setTitle(sr.getIncident().getTitle());
                    dto.setRequesterName(sr.getRequestedBy().getFullName());
                    dto.setMessage(sr.getMessage());
                    dto.setStatus(sr.getStatus().name());
                    dto.setCreatedAt(sr.getCreatedAt().toString());
                    return dto;
                })
                .toList();
    }

    @Transactional
    public void approveSupportRequest(Long requestId, User manager) {

        SupportRequest sr = supportRepo.findById(requestId)
                .orElseThrow(() -> new RuntimeException("Support request not found"));

        if (sr.getStatus() != SupportStatus.PENDING)
            throw new RuntimeException("Yêu cầu này đã được xử lý");

        sr.setStatus(SupportStatus.APPROVED);
        sr.setApprovedBy(manager);
        sr.setApprovedAt(LocalDateTime.now());

        supportRepo.save(sr);

        // ghi log sự cố
        logService.addLog(
                sr.getIncident(),
                manager,
                "SUPPORT_APPROVED",
                sr.getIncident().getStatus().name(),
                sr.getIncident().getStatus().name(),
                "Duyệt yêu cầu hỗ trợ"
        );

        // realtime cho người yêu cầu
        broker.convertAndSend(
                "/topic/user/" + sr.getRequestedBy().getId() + "/support",
                Map.of(
                        "type", "SUPPORT_APPROVED",
                        "incidentId", sr.getIncident().getId(),
                        "message", sr.getMessage()
                )
        );
    }

    public List<SupportRequestListDto> getRequests(String status) {
        List<SupportRequest> list;

        if (status == null || status.isEmpty()) {
            list = supportRepo.findAllByOrderByCreatedAtDesc();
        } else {
            list = supportRepo.findByStatusOrderByCreatedAtDesc(SupportStatus.valueOf(status));
        }

        return list.stream().map(this::toListDto).toList();
    }

    private SupportRequestListDto toListDto(SupportRequest sr) {
        SupportRequestListDto dto = new SupportRequestListDto();
        dto.setId(sr.getId());
        dto.setIncidentId(sr.getIncident().getId());
        dto.setIncidentCode(sr.getIncident().getIncidentCode());
        dto.setTitle(sr.getIncident().getTitle());
        dto.setRequesterName(sr.getRequestedBy().getFullName());
        dto.setMessage(sr.getMessage());
        dto.setStatus(sr.getStatus().name());
        dto.setCreatedAt(sr.getCreatedAt().toString());
        return dto;
    }

    @Transactional
    public void rejectSupportRequest(Long id, User manager, String reason) {

        SupportRequest sr = supportRepo.findById(id)
                .orElseThrow(() -> new RuntimeException("Support request not found"));

        if (sr.getStatus() != SupportStatus.PENDING) {
            throw new RuntimeException("Yêu cầu đã được xử lý rồi");
        }

        sr.setStatus(SupportStatus.REJECTED);
        sr.setRejectedBy(manager);
        sr.setRejectedAt(LocalDateTime.now());
        sr.setRejectReason(reason);
        supportRepo.save(sr);

        // Ghi log sự cố
        logService.addLog(
                sr.getIncident(),
                manager,
                "SUPPORT_REJECT",
                sr.getIncident().getStatus().name(),
                sr.getIncident().getStatus().name(),
                "Từ chối yêu cầu hỗ trợ: " + reason
        );

        // Gửi realtime về người yêu cầu
        broker.convertAndSend(
                "/topic/user/" + sr.getRequestedBy().getId() + "/support",
                Map.of(
                        "type", "SUPPORT_REJECTED",
                        "incidentId", sr.getIncident().getId(),
                        "incidentCode", sr.getIncident().getIncidentCode(),
                        "reason", reason
                )
        );
    }



}
