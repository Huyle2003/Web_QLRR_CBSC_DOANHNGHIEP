// src/main/java/ldh/sinhvien/webqlrr/models/Incidents/Services/NotificationService.java
package ldh.sinhvien.webqlrr.models.Incidents.Services;

import com.fasterxml.jackson.databind.ObjectMapper;
import com.fasterxml.jackson.databind.node.ObjectNode;
import ldh.sinhvien.webqlrr.models.Incidents.Entities.*;
import ldh.sinhvien.webqlrr.models.Incidents.IncidentStatus;
import ldh.sinhvien.webqlrr.models.Incidents.Repositories.*;
import lombok.RequiredArgsConstructor;
import org.springframework.messaging.simp.SimpMessagingTemplate;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.time.Instant;
import java.util.List;
import java.util.Map;

@Service
@RequiredArgsConstructor
public class NotificationService {

    private final NotificationRepository notificationRepo;
    private final UserRepository userRepo;
    private final DepartmentRepository deptRepo;
    private final DepartmentAssignmentRepository deptAssignRepo;
    private final AssignmentRepository assignmentRepo;
    private final SimpMessagingTemplate broker; // ⬅️ THÊM

    private final ObjectMapper mapper = new ObjectMapper();

    // ======================== PUBLIC HELPERS (được Controller gọi) ========================

    /** Gửi lại count unread qua WS cho user */
    public void pushUnreadCount(Long userId) {
        long unread = notificationRepo.countByUserIdAndReadIsFalse(userId);
        broker.convertAndSendToUser(
                String.valueOf(userId),
                "/queue/notifications-count",
                Map.of("type", "NOTI_COUNT", "unread", unread)
        );
    }

    /** Nếu muốn đẩy 1 item vừa cập nhật (tuỳ chọn) */
    public void pushPatchedNotification(Long userId, Notification n) {
        broker.convertAndSendToUser(
                String.valueOf(userId),
                "/queue/notifications",
                Map.of(
                        "type", "NOTI_PATCHED",
                        "data", Map.of(
                                "id", n.getId(),
                                "read", n.isRead()
                        )
                )
        );
    }

    // ======================== BUSINESS EVENTS ========================

    @Transactional
    public void notifyIncidentCreated(Incident incident) {
        List<Long> managerIds = userRepo.findUserIdsByRoleCode("MANAGER");
        for (Long uid : managerIds) {
            Notification n = saveNotification(uid, incident, "INCIDENT_CREATED", "system");
            // WS: push item + cập nhật count
            pushNewNotification(uid, n);
        }
    }

    @Transactional
    public void notifyAssignedToDepartment(DepartmentAssignment assignment) {
        Department dept = assignment.getDepartment();
        if (dept == null) return;
        User manager = dept.getManager();
        if (manager != null) {
            Notification n = saveNotification(manager.getId(), assignment.getIncident(), "INCIDENT_ASSIGNED_DEPT", "system");
            pushNewNotification(manager.getId(), n);
        }
    }

    @Transactional
    public void notifyAssignedToOperator(Assignment task) {
        if (task.getAssignee() == null) return;
        Notification n = saveNotification(task.getAssignee().getId(), task.getIncident(), "INCIDENT_ASSIGNED_OPERATOR", "system");
        pushNewNotification(task.getAssignee().getId(), n);
    }

    @Transactional
    public void notifyIncidentUpdated(Incident incident, IncidentStatus newStatus, User actor) {
        Long reporterId = incident.getReporter() != null ? incident.getReporter().getId() : null;
        List<Long> managerIds = userRepo.findUserIdsByRoleCode("MANAGER");
        Long deptManagerId = deptAssignRepo.findTopByIncident_IdOrderByAssignedAtDesc(incident.getId())
                .map(d -> d.getDepartment().getManager() != null ? d.getDepartment().getManager().getId() : null)
                .orElse(null);
        Long operatorId = assignmentRepo.findFirstByIncident_IdAndActiveTrueOrderByIdDesc(incident.getId())
                .map(a -> a.getAssignee() != null ? a.getAssignee().getId() : null)
                .orElse(null);

        new java.util.HashSet<>(List.of(reporterId, deptManagerId, operatorId))
                .forEach(uid -> {
                    if (uid != null && (actor == null || !uid.equals(actor.getId()))) {
                        Notification n = saveNotification(uid, incident, "INCIDENT_UPDATED", "system", newStatus);
                        pushNewNotification(uid, n);
                    }
                });

        for (Long mid : managerIds) {
            if (mid != null && (actor == null || !mid.equals(actor.getId()))) {
                Notification n = saveNotification(mid, incident, "INCIDENT_UPDATED", "system", newStatus);
                pushNewNotification(mid, n);
            }
        }
    }

    @Transactional
    public void notifyResolved(Incident incident, User actor) {
        Long reporterId = incident.getReporter() != null ? incident.getReporter().getId() : null;
        if (reporterId != null && (actor == null || !reporterId.equals(actor.getId()))) {
            Notification n = saveNotification(reporterId, incident, "INCIDENT_RESOLVED", "system");
            pushNewNotification(reporterId, n);
        }
    }

    @Transactional
    public void notifyRejected(Incident incident, User actor) {
        Long reporterId = incident.getReporter() != null ? incident.getReporter().getId() : null;
        if (reporterId != null && (actor == null || !reporterId.equals(actor.getId()))) {
            Notification n = saveNotification(reporterId, incident, "INCIDENT_REJECTED", "system");
            pushNewNotification(reporterId, n);
        }
    }

    @Transactional
    public void notifyClosed(Incident incident, User actor) {
        Long reporterId = incident.getReporter() != null ? incident.getReporter().getId() : null;
        Long operatorId = assignmentRepo.findFirstByIncident_IdAndActiveTrueOrderByIdDesc(incident.getId())
                .map(a -> a.getAssignee() != null ? a.getAssignee().getId() : null)
                .orElse(null);

        if (reporterId != null && (actor == null || !reporterId.equals(actor.getId()))) {
            Notification n = saveNotification(reporterId, incident, "INCIDENT_CLOSED", "system");
            pushNewNotification(reporterId, n);
        }
        if (operatorId != null && (actor == null || !operatorId.equals(actor.getId()))) {
            Notification n = saveNotification(operatorId, incident, "INCIDENT_CLOSED", "system");
            pushNewNotification(operatorId, n);
        }
    }

    // ======================== PRIVATE CORE ========================

    private void pushNewNotification(Long userId, Notification n) {
        // 1) đẩy item mới (tuỳ bạn hiển thị ở UI)
        broker.convertAndSendToUser(
                String.valueOf(userId),
                "/queue/notifications",
                Map.of(
                        "type", "NOTI_NEW",
                        "data", Map.of(
                                "id", n.getId(),
                                "type", n.getType(),
                                "createdAt", n.getCreatedAt().toString(),
                                "payload", n.getPayload()
                        )
                )
        );
        // 2) đẩy lại tổng unread
        pushUnreadCount(userId);
    }

    private Notification saveNotification(Long userId, Incident incident, String type, String channel) {
        return saveNotification(userId, incident, type, channel, incident.getStatus());
    }

    private Notification saveNotification(Long userId, Incident incident, String type, String channel, IncidentStatus status) {
        try {
            ObjectNode payload = mapper.createObjectNode();
            payload.put("incidentId", incident.getId());
            payload.put("incidentCode", incident.getIncidentCode());
            payload.put("title", incident.getTitle());
            payload.put("severity", incident.getSeverity().name());
            payload.put("reporterId", incident.getReporter() != null ? incident.getReporter().getId() : null);
            payload.put("reporterName", incident.getReporter() != null ? incident.getReporter().getFullName() : null);
            payload.put("status", status != null ? status.name() : null);

            Notification n = new Notification();
            n.setUserId(userId);
            n.setRefIncidentId(incident.getId());
            n.setType(type);
            n.setChannel(channel);
            n.setPayload(payload);
            n.setRead(false);
            n.setCreatedAt(Instant.now());
            notificationRepo.save(n);
            return n;
        } catch (Exception e) {
            System.err.println("❌ Lỗi lưu thông báo: " + e.getMessage());
            throw e;
        }
    }
}
