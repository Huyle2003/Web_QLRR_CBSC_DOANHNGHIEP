// src/main/java/.../controllers/AssignIncidentController.java
package ldh.sinhvien.webqlrr.models.Incidents.Controllers;

import ldh.sinhvien.webqlrr.models.Incidents.Dtos.AssignRequest;
import ldh.sinhvien.webqlrr.models.Incidents.Services.AssignService;
import ldh.sinhvien.webqlrr.models.Incidents.Entities.User;
import ldh.sinhvien.webqlrr.models.Incidents.Repositories.UserRepository;
import org.springframework.http.ResponseEntity;
import org.springframework.security.core.Authentication;
import org.springframework.web.bind.annotation.*;

import java.util.Map;

@RestController
@RequestMapping("/v1/incidents")
public class AssignIncidentController {

    private final AssignService assignService;
    private final UserRepository userRepo;

    public AssignIncidentController(AssignService assignService, UserRepository userRepo) {
        this.assignService = assignService;
        this.userRepo = userRepo;
    }

    @PostMapping("/{id}/assign")
    public ResponseEntity<?> assignIncident(
            @PathVariable Long id,
            @RequestBody AssignRequest body,
            Authentication authentication) {

        if (authentication == null || !(authentication.getPrincipal() instanceof User)) {
            return ResponseEntity.status(401)
                    .body(Map.of("error", "Không tìm thấy người dùng đang đăng nhập"));
        }

        User currentUser = (User) authentication.getPrincipal();
        System.out.println("User assigning: " + currentUser.getEmail());

        assignService.assign(id, currentUser.getId(), body);

        // Trả về JSON thay vì plain text
        return ResponseEntity.ok(Map.of("message", "Assigned successfully"));
    }

    @PostMapping("/{id}/accept")
    public ResponseEntity<?> accept(@PathVariable Long id, Authentication authentication) {
        if (authentication == null || !(authentication.getPrincipal() instanceof User)) {
            return ResponseEntity.status(401).body(Map.of("error", "Không tìm thấy người dùng đang đăng nhập"));
        }
        User me = (User) authentication.getPrincipal();
        assignService.accept(id, me.getId());
        return ResponseEntity.ok(Map.of("message", "Đã nhận việc"));
    }

}
