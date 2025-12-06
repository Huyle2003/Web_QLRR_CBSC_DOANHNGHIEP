package ldh.sinhvien.webqlrr.models.Incidents.Controllers;
import ldh.sinhvien.webqlrr.models.Incidents.Entities.Location;
import ldh.sinhvien.webqlrr.models.Incidents.Entities.RiskCategory;
import ldh.sinhvien.webqlrr.models.Incidents.Repositories.LocationRepository;
import ldh.sinhvien.webqlrr.models.Incidents.Repositories.RiskCategoryRepository;
import ldh.sinhvien.webqlrr.models.Incidents.Dtos.OperatorDto;
import ldh.sinhvien.webqlrr.models.Incidents.Repositories.UserRepository;
import org.springframework.security.access.prepost.PreAuthorize;
import org.springframework.web.bind.annotation.*;

import java.util.List;

@RestController
@RequestMapping("/v1/catalog")
public class CatalogController {
    private final RiskCategoryRepository catRepo;
    private final LocationRepository locRepo;
    private final UserRepository operatorsRepo;

    public CatalogController(RiskCategoryRepository catRepo, LocationRepository locRepo, UserRepository operatorsRepo) {
        this.catRepo = catRepo;
        this.locRepo = locRepo;
        this.operatorsRepo = operatorsRepo;

    }

    @GetMapping("/categories")
    @PreAuthorize("isAuthenticated()")
    public List<RiskCategory> categories() { return catRepo.findAll(); }

    @GetMapping("/locations")
    @PreAuthorize("isAuthenticated()")
    public List<Location> locations() { return locRepo.findAll(); }

    @GetMapping("/operators")
    @PreAuthorize("isAuthenticated()")
    public List<OperatorDto> operators() {
        return operatorsRepo.findOperators("TECH");
    }

}
