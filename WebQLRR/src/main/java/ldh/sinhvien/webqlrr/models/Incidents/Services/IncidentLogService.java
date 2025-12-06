package ldh.sinhvien.webqlrr.models.Incidents.Services;

import ldh.sinhvien.webqlrr.models.Incidents.Dtos.IncidentLogResponse;
import ldh.sinhvien.webqlrr.models.Incidents.Entities.Incident;
import ldh.sinhvien.webqlrr.models.Incidents.Entities.IncidentLog;
import ldh.sinhvien.webqlrr.models.Incidents.Entities.User;
import ldh.sinhvien.webqlrr.models.Incidents.Repositories.IncidentLogRepository;
import org.springframework.stereotype.Service;

import java.util.List;
import java.util.UUID;
import java.util.stream.Collectors;

@Service
public class IncidentLogService {
    private final IncidentLogRepository repo;

    public IncidentLogService(IncidentLogRepository repo) {
        this.repo = repo;
    }

    public List<IncidentLogResponse> getLogs(Long incidentId) {
        return repo.findByIncidentIdOrderByCreatedAtAsc(incidentId)
                .stream()
                .map(log -> {
                    String actorName = (log.getActor() != null)
                            ? log.getActor().getFullName()
                            : "Hệ thống";

                    String message = switch (log.getAction()) {
                        case "CREATED" -> actorName + " đã tạo sự cố";
                        case "ASSIGNED" -> actorName + " đã phân công xử lý";
                        case "STATUS_CHANGED" -> actorName + " đổi trạng thái từ "
                                + log.getOldStatus() + " → " + log.getNewStatus();
                        default -> actorName + " " + log.getAction();
                    };

                    if (log.getNote() != null && !log.getNote().isEmpty()) {
                        message += " (" + log.getNote() + ")";
                    }

                    return new IncidentLogResponse(message, log.getAction(), log.getCreatedAt());
                })
                .collect(Collectors.toList());
    }
    public List<IncidentLogResponse> getComments(Long incidentId) {
        return repo.findByIncidentIdOrderByCreatedAtAsc(incidentId)
                .stream()
                .map(log -> new IncidentLogResponse(
                        (log.getActor() != null ? log.getActor().getFullName() : "Hệ thống"),
                        log.getAction(),
                        log.getCreatedAt()
                ))
                .collect(Collectors.toList());
    }

    public void addLog(
            Incident incident,
            User actor,
            String action,
            String oldStatus,
            String newStatus,
            String note
    ) {
        IncidentLog log = new IncidentLog();
        log.setIncident(incident);
        log.setActor(actor);
        log.setAction(action);
        log.setOldStatus(oldStatus);
        log.setNewStatus(newStatus);
        log.setNote(note);

        repo.save(log);
    }

}