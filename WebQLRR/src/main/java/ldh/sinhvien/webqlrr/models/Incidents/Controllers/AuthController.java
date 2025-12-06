package ldh.sinhvien.webqlrr.models.Incidents.Controllers;

import ldh.sinhvien.webqlrr.models.Incidents.Dtos.LoginRequest;
import ldh.sinhvien.webqlrr.models.Incidents.Dtos.LoginResponse;
import ldh.sinhvien.webqlrr.models.Incidents.Dtos.MeResponse;
import ldh.sinhvien.webqlrr.models.Incidents.Dtos.UserDto;
import ldh.sinhvien.webqlrr.models.Incidents.Entities.Department;
import ldh.sinhvien.webqlrr.models.Incidents.Entities.User;
import ldh.sinhvien.webqlrr.models.Incidents.Repositories.DepartmentRepository;
import ldh.sinhvien.webqlrr.models.Incidents.Repositories.UserRepository;
import ldh.sinhvien.webqlrr.models.Incidents.Services.UserInterface;
import org.springframework.http.ResponseEntity;
import org.springframework.security.core.annotation.AuthenticationPrincipal;
import org.springframework.web.bind.annotation.*;

@RestController
@RequestMapping("v1/auth")
public class AuthController {

    private final UserInterface userService;
    private final UserRepository userRepo;
    private final DepartmentRepository deptRepo;
    public AuthController(UserInterface userService, UserRepository userRepo, DepartmentRepository deptRepo) {
        this.userService = userService;
        this.userRepo = userRepo;
        this.deptRepo = deptRepo;
    }

    @PostMapping("/login")
    public ResponseEntity<?> login(@RequestBody LoginRequest request) {
        LoginResponse auth = userService.authencate(request);
        return ResponseEntity.ok(auth);
    }
    @GetMapping("/me")
    public MeResponse me(@AuthenticationPrincipal User me) {
        User u = userRepo.findByIdFetchRole(me.getId())
                .orElseThrow(() -> new RuntimeException("User not found"));

        String roleCode = (u.getRole() != null) ? u.getRole().getCode() : null;

        // ✨ LẤY PHÒNG BAN THEO QUYỀN QUẢN LÝ (manager_id)
        Department dept = deptRepo.findByManager_Id(u.getId()).orElse(null);

        Long deptId = (dept != null) ? dept.getId() : null;
        String deptName = (dept != null) ? dept.getName() : null;

        return new MeResponse(
                u.getId(), u.getUsername(), u.getFullName(), u.getEmail(), roleCode,
                deptId, deptName
        );


    }
}