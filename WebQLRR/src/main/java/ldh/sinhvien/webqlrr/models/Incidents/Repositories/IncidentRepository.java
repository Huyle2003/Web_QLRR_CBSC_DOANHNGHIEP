package ldh.sinhvien.webqlrr.models.Incidents.Repositories;

import ldh.sinhvien.webqlrr.models.Incidents.Entities.Incident;
import ldh.sinhvien.webqlrr.models.Incidents.Entities.User;
import ldh.sinhvien.webqlrr.models.Incidents.IncidentStatus;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;

import java.util.List;

public interface IncidentRepository extends JpaRepository<Incident, Long> {
    List<Incident> findByReporterOrderByCreatedAtDesc(User reporter);
    boolean existsByIncidentCode(String incidentCode);
    List<Incident> findAllByOrderByCreatedAtDesc();

    @Query("SELECT i.status, COUNT(i) FROM Incident i GROUP BY i.status")
    List<Object[]> countByStatus();

    List<Incident> findByStatusOrderByCreatedAtDesc(IncidentStatus status);

}
