package ldh.sinhvien.webqlrr.models.Incidents.Repositories;

import ldh.sinhvien.webqlrr.models.Incidents.Entities.SupportRequest;
import ldh.sinhvien.webqlrr.models.Incidents.SupportStatus;
import org.springframework.data.jpa.repository.JpaRepository;

import java.util.List;

public interface SupportRequestRepository extends JpaRepository<SupportRequest, Long> {


    List<SupportRequest> findByStatusOrderByCreatedAtDesc(SupportStatus status);

    List<SupportRequest> findByDepartment_IdOrderByCreatedAtDesc(Long departmentId);

    List<SupportRequest> findAllByOrderByCreatedAtDesc();

}

