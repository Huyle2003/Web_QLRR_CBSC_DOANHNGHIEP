package ldh.sinhvien.webqlrr.models.Incidents.Controllers;

import ldh.sinhvien.webqlrr.models.Incidents.Dtos.DepartmentDTO;
import ldh.sinhvien.webqlrr.models.Incidents.Entities.Department;
import ldh.sinhvien.webqlrr.models.Incidents.Services.DepartmentService;
import org.springframework.security.access.prepost.PreAuthorize;
import org.springframework.web.bind.annotation.*;

import java.util.List;

@RestController
@RequestMapping("/v1/departments")
public class DepartmentController {

    private final DepartmentService departmentService;

    public DepartmentController(DepartmentService departmentService) {
        this.departmentService = departmentService;
    }

    @GetMapping
    public List<DepartmentDTO> getAllDepartments() {
        return departmentService.getAllDepartments();
    }
}