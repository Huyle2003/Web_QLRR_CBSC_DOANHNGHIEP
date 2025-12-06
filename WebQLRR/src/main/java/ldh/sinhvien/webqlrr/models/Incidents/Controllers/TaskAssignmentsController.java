package ldh.sinhvien.webqlrr.models.Incidents.Controllers;

import ldh.sinhvien.webqlrr.models.Incidents.Dtos.AssignmentDto;
import ldh.sinhvien.webqlrr.models.Incidents.Entities.User;
import ldh.sinhvien.webqlrr.models.Incidents.Services.TaskAssignService;
import org.springframework.http.ResponseEntity;
import org.springframework.security.core.Authentication;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.RestController;

import java.util.List;

@RestController
public class TaskAssignmentsController {

    private final TaskAssignService assignService;

    public TaskAssignmentsController(TaskAssignService assignService) {
        this.assignService = assignService;
    }

    @GetMapping("/v1/incidents/assignments/me")
    public ResponseEntity<List<AssignmentDto>> getMyAssignments(Authentication authentication) {
        if (authentication == null || !(authentication.getPrincipal() instanceof User)) {
            return ResponseEntity.status(401).build();
        }
        User currentUser = (User) authentication.getPrincipal();
        List<AssignmentDto> assignments = assignService.getAssignmentsForUser(currentUser.getId());
        return ResponseEntity.ok(assignments);
    }
}
