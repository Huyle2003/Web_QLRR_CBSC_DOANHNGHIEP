package ldh.sinhvien.webqlrr.models.Incidents.Repositories;

import ldh.sinhvien.webqlrr.models.Incidents.Entities.Department;
import org.springframework.data.jpa.repository.JpaRepository;

import java.util.Optional;
import java.util.UUID;

public interface DepartmentRepository extends JpaRepository<Department, Long> {
    Optional<Department> findByManager_Id(Long managerId);
}

