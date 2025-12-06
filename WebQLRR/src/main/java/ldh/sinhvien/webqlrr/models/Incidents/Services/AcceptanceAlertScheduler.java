// ldh/sinhvien/webqlrr/models/Incidents/Services/AcceptanceAlertScheduler.java
package ldh.sinhvien.webqlrr.models.Incidents.Services;

import ldh.sinhvien.webqlrr.models.Incidents.Entities.Assignment;
import ldh.sinhvien.webqlrr.models.Incidents.IncidentStatus;
import ldh.sinhvien.webqlrr.models.Incidents.Repositories.AssignmentRepository;
import lombok.RequiredArgsConstructor;
import org.springframework.scheduling.annotation.Scheduled;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.time.LocalDateTime;

@Service
@RequiredArgsConstructor
public class AcceptanceAlertScheduler {

    private final AssignmentRepository assignmentRepo;
    private final IncidentAlertService alertService;

    @Scheduled(fixedDelay = 20_000)
    @Transactional
    public void warnIfUnacknowledgedOver1Min() {
        LocalDateTime cutoff = LocalDateTime.now().minusMinutes(1);
        var list = assignmentRepo.findOverdueUnacknowledged(IncidentStatus.AWAITING_ACCEPTANCE, cutoff);

        for (Assignment a : list) {
            alertService.ensureUnackTimeoutAlert(a.getIncident());
        }
    }
}
