package ldh.sinhvien.webqlrr.models.Incidents.Repositories;

import ldh.sinhvien.webqlrr.models.Incidents.Entities.DepartmentAssignment;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.stereotype.Repository;

import java.util.List;
import java.util.Optional;

@Repository
public interface DepartmentAssignmentRepository extends JpaRepository<DepartmentAssignment, Long> {
    List<DepartmentAssignment> findByDepartment_Id(Long departmentId);
    Optional<DepartmentAssignment> findTopByIncident_IdOrderByAssignedAtDesc(Long incidentId);
    List<DepartmentAssignment> findByIncident_IdOrderByAssignedAtDesc(Long incidentId);

}
