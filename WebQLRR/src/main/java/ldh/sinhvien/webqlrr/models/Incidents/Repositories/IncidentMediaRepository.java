package ldh.sinhvien.webqlrr.models.Incidents.Repositories;

import ldh.sinhvien.webqlrr.models.Incidents.Entities.Incident;
import ldh.sinhvien.webqlrr.models.Incidents.Entities.IncidentMedia;
import org.springframework.data.jpa.repository.JpaRepository;

import java.util.List;

public interface IncidentMediaRepository extends JpaRepository<IncidentMedia, Long> {
    List<IncidentMedia> findByIncidentId(Long incidentId);


}
