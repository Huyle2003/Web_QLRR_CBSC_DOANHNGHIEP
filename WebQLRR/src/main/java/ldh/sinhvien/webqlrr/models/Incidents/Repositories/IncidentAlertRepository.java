package ldh.sinhvien.webqlrr.models.Incidents.Repositories;

import ldh.sinhvien.webqlrr.models.Incidents.Entities.IncidentAlert;
import org.springframework.data.jpa.repository.JpaRepository;

import java.util.List;
import java.util.Optional;

public interface IncidentAlertRepository extends JpaRepository<IncidentAlert, Long> {
    Optional<IncidentAlert> findByIncident_IdAndTypeAndClearedAtIsNull(Long incidentId, String type);
    List<IncidentAlert> findByDepartment_IdAndClearedAtIsNull(Long deptId);
    List<IncidentAlert> findByIncident_IdAndClearedAtIsNull(Long incidentId);
}
