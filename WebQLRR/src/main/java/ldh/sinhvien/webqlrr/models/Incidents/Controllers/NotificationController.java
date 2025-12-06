// src/main/java/ldh/sinhvien/webqlrr/models/Incidents/Controllers/NotificationController.java
package ldh.sinhvien.webqlrr.models.Incidents.Controllers;

import ldh.sinhvien.webqlrr.models.Incidents.Entities.Notification;
import ldh.sinhvien.webqlrr.models.Incidents.Repositories.NotificationRepository;
import ldh.sinhvien.webqlrr.Helpers.AuthUtils;
import ldh.sinhvien.webqlrr.models.Incidents.Services.NotificationService;
import lombok.RequiredArgsConstructor;
import org.springframework.data.domain.PageRequest;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;

import java.time.Instant;
import java.util.List;
import java.util.Map;

@RestController
@RequestMapping("/v1/notifications")
@RequiredArgsConstructor
public class NotificationController {
    private final NotificationRepository repo;
    private final AuthUtils auth;
    private final NotificationService notiService; // ⬅️ THÊM

    @GetMapping("/me")
    public List<Notification> myNotifications(
            @RequestParam(required = false) Boolean read,
            @RequestParam(defaultValue = "20") int limit
    ) {
        Long uid = auth.currentUserIdOrThrow();
        int lim = Math.min(Math.max(limit, 1), 100);
        return repo.findByUser(uid, read, PageRequest.of(0, lim));
    }

    @GetMapping("/count-unread")
    public Map<String, Long> countUnread() {
        Long uid = auth.currentUserIdOrThrow();
        return Map.of("unread", repo.countByUserIdAndReadIsFalse(uid));
    }

    @PatchMapping("/{id}")
    public ResponseEntity<?> toggleRead(@PathVariable Long id, @RequestBody Map<String, Object> body) {
        boolean read = Boolean.TRUE.equals(body.get("read"));
        return repo.findById(id)
                .map(n -> {
                    n.setRead(read);
                    n.setReadAt(read ? Instant.now() : null);
                    repo.save(n);
                    // 🔔 Đẩy lại count cho user
                    Long uid = n.getUserId();
                    if (uid != null) {
                        notiService.pushUnreadCount(uid);
                        // (tuỳ chọn) đẩy item vừa cập nhật
                        notiService.pushPatchedNotification(uid, n);
                    }
                    return ResponseEntity.noContent().build();
                })
                .orElse(ResponseEntity.notFound().build());
    }

    @PostMapping("/mark-all-read")
    public ResponseEntity<?> markAllRead() {
        Long uid = auth.currentUserIdOrThrow();
        List<Notification> list = repo.findByUser(uid, false, PageRequest.of(0, 1000));
        for (Notification n : list) {
            n.setRead(true);
            n.setReadAt(Instant.now());
        }
        repo.saveAll(list);
        // 🔔 Đẩy lại count = 0
        notiService.pushUnreadCount(uid);
        return ResponseEntity.noContent().build();
    }
}
