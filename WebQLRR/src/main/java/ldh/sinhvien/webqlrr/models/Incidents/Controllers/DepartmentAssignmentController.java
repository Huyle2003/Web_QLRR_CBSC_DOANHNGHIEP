package ldh.sinhvien.webqlrr.models.Incidents.Controllers;

import ldh.sinhvien.webqlrr.models.Incidents.Dtos.AssignMultiDepartmentRequest;
import ldh.sinhvien.webqlrr.models.Incidents.Entities.DepartmentAssignment;
import ldh.sinhvien.webqlrr.models.Incidents.Services.DepartmentAssignmentService;
import org.springframework.http.ResponseEntity;
import org.springframework.security.access.prepost.PreAuthorize;
import org.springframework.web.bind.annotation.*;

import java.util.List;
import java.util.Map;

@RestController
@RequestMapping("/v1/department-assignments")
public class DepartmentAssignmentController {

    private final DepartmentAssignmentService service;

    public DepartmentAssignmentController(DepartmentAssignmentService service) {
        this.service = service;
    }


    @PostMapping
    public DepartmentAssignment assignToDepartment(@RequestBody Map<String, Object> payload) {
        Long incidentId = Long.valueOf(payload.get("incidentId").toString());
        Long departmentId = Long.valueOf(payload.get("departmentId").toString());
        Long userId = Long.valueOf(payload.get("userId").toString());
        String note = (String) payload.getOrDefault("note", "");
        return service.assignToDepartment(incidentId, departmentId, userId, note);
    }

    @PostMapping("/multi")
    public List<DepartmentAssignment> assignMulti(@RequestBody AssignMultiDepartmentRequest req) {
        return service.assignToMultipleDepartments(req);
    }

    // 🟢 Lấy tất cả
    @GetMapping
    public ResponseEntity<List<DepartmentAssignment>> getAll() {
        return ResponseEntity.ok(service.getAllAssignments());
    }

    // 🟢 Lấy theo phòng ban
    @GetMapping("/department/{deptId}")
    public ResponseEntity<List<DepartmentAssignment>> getByDepartment(@PathVariable Long deptId) {
        return ResponseEntity.ok(service.getAssignmentsByDepartment(deptId));
    }
    @GetMapping("/list-by-incidents")
    @PreAuthorize("hasAnyRole('ADMIN','MANAGER','DEPT_MANAGER')") // hoặc hasAnyAuthority(...) tuỳ bạn
    public ResponseEntity<?> listByIncidents(
            @RequestParam(name = "incidentIds", required = false) List<Long> incidentIds,
            @RequestParam(name = "ids", required = false) List<Long> ids // fallback
    ) {
        List<Long> finalIds = (incidentIds != null && !incidentIds.isEmpty()) ? incidentIds : ids;
        if (finalIds == null || finalIds.isEmpty()) {
            return ResponseEntity.badRequest().body(Map.of("error", "incidentIds is required"));
        }
        return ResponseEntity.ok(service.getAssignmentsByIncidentIds(finalIds));
    }
}

