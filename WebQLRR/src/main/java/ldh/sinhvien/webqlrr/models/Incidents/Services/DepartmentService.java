package ldh.sinhvien.webqlrr.models.Incidents.Services;

import ldh.sinhvien.webqlrr.models.Incidents.Dtos.DepartmentDTO;
import ldh.sinhvien.webqlrr.models.Incidents.Entities.Department;
import ldh.sinhvien.webqlrr.models.Incidents.Entities.User;
import ldh.sinhvien.webqlrr.models.Incidents.Repositories.DepartmentRepository;
import org.springframework.stereotype.Service;

import java.util.List;
import java.util.stream.Collectors;

@Service
public class DepartmentService {

    private final DepartmentRepository departmentRepo;

    public DepartmentService(DepartmentRepository departmentRepo) {
        this.departmentRepo = departmentRepo;
    }

    public List<DepartmentDTO> getAllDepartments() {
        return departmentRepo.findAll()
                .stream()
                .map(d -> {
                    User manager = d.getManager();
                    return new DepartmentDTO(
                            d.getId(),
                            d.getName(),
                            d.getDescription(),
                            manager != null ? manager.getId() : null,
                            manager != null ? manager.getFullName() : null
                    );
                })
                .collect(Collectors.toList());
    }
}