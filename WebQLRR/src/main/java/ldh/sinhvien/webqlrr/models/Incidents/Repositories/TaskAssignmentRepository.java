package ldh.sinhvien.webqlrr.models.Incidents.Repositories;

import ldh.sinhvien.webqlrr.models.Incidents.Entities.Assignment;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;

import java.util.List;

public interface TaskAssignmentRepository extends JpaRepository<Assignment, Long> {

    @Query("SELECT a FROM Assignment a " +
            "JOIN FETCH a.incident i " +
            "WHERE a.assignee.id = :userId AND a.active = true " +
            "ORDER BY a.dueAt ASC")
    List<Assignment> findActiveAssignmentsByUserId(Long userId);
}