// ldh/sinhvien/webqlrr/models/Incidents/Controllers/IncidentAlertController.java
package ldh.sinhvien.webqlrr.models.Incidents.Controllers;

import ldh.sinhvien.webqlrr.models.Incidents.Repositories.IncidentAlertRepository;
import lombok.RequiredArgsConstructor;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;

import java.util.LinkedHashMap;

@RestController
@RequiredArgsConstructor
@RequestMapping("/v1/alerts") // ✅ tránh xung đột /v1/incidents/{id}
public class IncidentAlertController {

    private final IncidentAlertRepository alertRepo;

    // GET /v1/alerts/department/1
    @GetMapping("/department/{deptId:\\d+}")
    public ResponseEntity<?> listByDepartment(@PathVariable Long deptId) {
        var list = alertRepo.findByDepartment_IdAndClearedAtIsNull(deptId);
        // có thể map ra DTO gọn; tạm trả trực tiếp entity (nếu JSON ok)
        return ResponseEntity.ok(
                list.stream().map(a -> {
                    var m = new LinkedHashMap<String, Object>();
                    m.put("alertId", a.getId());
                    m.put("incidentId", a.getIncident().getId());      // ✅ phẳng
                    m.put("incidentCode", a.getIncident().getIncidentCode());
                    m.put("title", a.getIncident().getTitle());
                    m.put("type", a.getType());
                    m.put("createdAt", a.getCreatedAt());
                    return m;
                }).toList()
        );
    }
}
