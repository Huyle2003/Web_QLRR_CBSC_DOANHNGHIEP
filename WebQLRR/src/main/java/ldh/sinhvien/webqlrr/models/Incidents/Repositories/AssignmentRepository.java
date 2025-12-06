package ldh.sinhvien.webqlrr.models.Incidents.Repositories;

import jakarta.transaction.Transactional;
import ldh.sinhvien.webqlrr.models.Incidents.Entities.Assignment;
import ldh.sinhvien.webqlrr.models.Incidents.IncidentStatus;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Modifying;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;

import java.time.LocalDateTime;
import java.util.List;
import java.util.Optional;

public interface AssignmentRepository extends JpaRepository<Assignment, Long> {
    @Modifying
    @Transactional
    @Query("UPDATE Assignment a SET a.active = false WHERE a.incident.id = :incidentId AND a.active = true")
    void deactivateActiveByIncidentId(Long incidentId);
    Optional<Assignment> findFirstByIncident_IdAndAssignee_IdAndActiveTrueOrderByIdDesc(Long incidentId, Long assigneeId);
    Optional<Assignment> findFirstByIncident_IdAndActiveTrueOrderByIdDesc(Long incidentId);
    boolean existsByIncident_IdAndAssignee_IdAndActiveTrue(Long incidentId, Long assigneeId);

    @Query("""
    select a from Assignment a
    where a.active = true
      and a.acknowledgedAt is null
      and a.incident.status = :status
      and a.createdAt <= :cutoff
  """)

    List<Assignment> findOverdueUnacknowledged(
            @Param("status") IncidentStatus status,
            @Param("cutoff") LocalDateTime cutoff
    );

}