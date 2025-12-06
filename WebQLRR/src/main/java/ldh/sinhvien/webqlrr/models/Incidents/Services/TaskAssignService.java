package ldh.sinhvien.webqlrr.models.Incidents.Services;

import ldh.sinhvien.webqlrr.models.Incidents.Dtos.AssignmentDto;
import ldh.sinhvien.webqlrr.models.Incidents.Entities.Assignment;
import ldh.sinhvien.webqlrr.models.Incidents.Entities.Incident;
import ldh.sinhvien.webqlrr.models.Incidents.Entities.User;
import ldh.sinhvien.webqlrr.models.Incidents.Repositories.TaskAssignmentRepository;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.time.format.DateTimeFormatter;
import java.util.List;

@Service
public class TaskAssignService {

    private final TaskAssignmentRepository assignmentRepo;
    private final NotificationService notificationService;

    public TaskAssignService(TaskAssignmentRepository assignmentRepo,
                             NotificationService notificationService) {
        this.assignmentRepo = assignmentRepo;
        this.notificationService = notificationService;
    }

    // 🔹 Lấy danh sách nhiệm vụ của 1 người
    public List<AssignmentDto> getAssignmentsForUser(Long userId) {
        List<Assignment> assignments = assignmentRepo.findActiveAssignmentsByUserId(userId);
        DateTimeFormatter formatter = DateTimeFormatter.ISO_LOCAL_DATE_TIME;

        return assignments.stream().map(a -> {
            AssignmentDto dto = new AssignmentDto();
            dto.setId(a.getId());

            AssignmentDto.IncidentDto incidentDto = new AssignmentDto.IncidentDto();
            incidentDto.setId(a.getIncident().getId());
            incidentDto.setCode(a.getIncident().getIncidentCode());
            incidentDto.setTitle(a.getIncident().getTitle());
            incidentDto.setStatus(a.getIncident().getStatus().name());
            dto.setIncident(incidentDto);

            dto.setDueAt(a.getDueAt() != null ? a.getDueAt().format(formatter) : null);
            return dto;
        }).toList();
    }

    // 🔹 (Mở rộng) Giao nhiệm vụ mới cho người xử lý
    @Transactional
    public Assignment createTask(Incident incident, User assignee, User assigner) {
        Assignment a = new Assignment();
        a.setIncident(incident);
        a.setAssignee(assignee);
        a.setAssignedBy(assigner);
        a.setActive(true);
        assignmentRepo.save(a);

        // 🔔 Gửi thông báo cho người được giao
        notificationService.notifyAssignedToOperator(a);

        return a;
    }
}
