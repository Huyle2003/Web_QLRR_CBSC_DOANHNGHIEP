package ldh.sinhvien.webqlrr.models.Incidents.Controllers;

import ldh.sinhvien.webqlrr.models.Incidents.Dtos.SupportRequestDto;
import ldh.sinhvien.webqlrr.models.Incidents.Entities.User;
import ldh.sinhvien.webqlrr.models.Incidents.Services.SupportService;
import org.springframework.http.ResponseEntity;
import org.springframework.security.core.Authentication;
import org.springframework.web.bind.annotation.*;

import java.util.Map;

@RestController
@RequestMapping("/v1/support")
public class SupportController {

    private final SupportService supportService;

    public SupportController(SupportService supportService) {
        this.supportService = supportService;
    }

    @PostMapping("/{id}/request-support")
    public ResponseEntity<?> requestSupport(
            @PathVariable Long id,
            @RequestBody SupportRequestDto req,
            Authentication auth
    ) {

        User me = (User) auth.getPrincipal();

        supportService.createSupportRequest(id, me, req.getMessage());

        return ResponseEntity.ok(Map.of(
                "message", "Yêu cầu hỗ trợ đã được gửi thành công"
        ));
    }

    @GetMapping("/requests/manager")
    public ResponseEntity<?> getRequestsForManager() {
        return ResponseEntity.ok(supportService.getAllPendingRequests());
    }

    @GetMapping("/requests")
    public ResponseEntity<?> getRequests(
            @RequestParam(required = false) String status,
            Authentication auth
    ) {
        User me = (User) auth.getPrincipal();
        return ResponseEntity.ok(supportService.getRequests(status));
    }

    @PostMapping("/{id}/approve")
    public ResponseEntity<?> approve(
            @PathVariable Long id,
            Authentication auth
    ) {
        User manager = (User) auth.getPrincipal();
        supportService.approveSupportRequest(id, manager);

        return ResponseEntity.ok(Map.of(
                "message", "Đã duyệt yêu cầu hỗ trợ"
        ));
    }

    @PostMapping("/{id}/reject")
    public ResponseEntity<?> rejectSupport(
            @PathVariable Long id,
            @RequestBody Map<String, String> body,
            Authentication auth
    ) {

        User me = (User) auth.getPrincipal();
        String reason = body.getOrDefault("reason", "");

        supportService.rejectSupportRequest(id, me, reason);

        return ResponseEntity.ok(Map.of(
                "message", "Đã từ chối yêu cầu hỗ trợ"
        ));
    }


}