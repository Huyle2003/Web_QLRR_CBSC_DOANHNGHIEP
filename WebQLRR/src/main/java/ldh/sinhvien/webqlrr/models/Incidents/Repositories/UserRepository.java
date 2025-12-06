package ldh.sinhvien.webqlrr.models.Incidents.Repositories;
import ldh.sinhvien.webqlrr.models.Incidents.Dtos.OperatorDto;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;
import org.springframework.stereotype.Repository;

import ldh.sinhvien.webqlrr.models.Incidents.Entities.User;
import org.springframework.data.jpa.repository.JpaRepository;

import java.util.List;
import java.util.Optional;
@Repository
public interface UserRepository extends JpaRepository<User, Long> {
    Optional<User> findByEmail(String email);

    @Query("SELECT new ldh.sinhvien.webqlrr.models.Incidents.Dtos.OperatorDto(u.id, u.fullName, u.email) " +
            "FROM User u WHERE u.role.code = :roleCode")
    List<OperatorDto> findOperators(@Param("roleCode") String roleCode);

    @Query("SELECT u FROM User u JOIN FETCH u.role WHERE u.id = :id")
    Optional<User> findByIdFetchRole(@Param("id") Long id);
    @Query("select u.id from User u where u.role.code = :roleCode and (u.isActive = true or u.isActive is null)")
    List<Long> findUserIdsByRoleCode(@Param("roleCode") String roleCode);


}