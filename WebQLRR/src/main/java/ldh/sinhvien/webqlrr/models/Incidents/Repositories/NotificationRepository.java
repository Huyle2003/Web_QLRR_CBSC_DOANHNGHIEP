package ldh.sinhvien.webqlrr.models.Incidents.Repositories;

import ldh.sinhvien.webqlrr.models.Incidents.Entities.Notification;
import org.springframework.data.domain.Pageable;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;

import java.util.List;

public interface NotificationRepository extends JpaRepository<Notification, Long> {

    @Query("""
           SELECT n FROM Notification n
            WHERE n.userId = :userId
              AND (:readState IS NULL OR n.read = :readState)
            ORDER BY n.createdAt DESC
           """)
    List<Notification> findByUser(Long userId, Boolean readState, Pageable pageable);
    long countByUserIdAndReadIsFalse(Long userId);

}
