package ldh.sinhvien.webqlrr.models.Incidents.Controllers;

import ldh.sinhvien.webqlrr.models.Incidents.Dtos.IncidentCreateRequest;
import ldh.sinhvien.webqlrr.models.Incidents.Dtos.IncidentMediaResponse;
import ldh.sinhvien.webqlrr.models.Incidents.Dtos.IncidentResponse;
import ldh.sinhvien.webqlrr.models.Incidents.IncidentStatus;
import ldh.sinhvien.webqlrr.models.Incidents.Repositories.IncidentMediaRepository;
import ldh.sinhvien.webqlrr.models.Incidents.Repositories.IncidentRepository;
import ldh.sinhvien.webqlrr.models.Incidents.Services.IncidentService;
import ldh.sinhvien.webqlrr.models.Incidents.Entities.User;
import org.springframework.http.HttpStatus;
import org.springframework.http.MediaType;
import org.springframework.http.ResponseEntity;
import org.springframework.security.access.prepost.PreAuthorize;
import org.springframework.security.core.annotation.AuthenticationPrincipal;
import org.springframework.web.bind.annotation.*;
import jakarta.validation.Valid;
import org.springframework.web.multipart.MultipartFile;
import org.springframework.web.server.ResponseStatusException;

import java.util.List;
import java.util.Map;

@RestController
@RequestMapping("/v1/incidents")
public class IncidentController {

    private final IncidentService service;
    private final IncidentRepository incidentRepository;
    private final IncidentMediaRepository incidentMediaRepository;

    // ✅ Inject cả 3 dependency vào constructor
    public IncidentController(
            IncidentService service,
            IncidentRepository incidentRepository,
            IncidentMediaRepository incidentMediaRepository
    ) {
        this.service = service;
        this.incidentRepository = incidentRepository;
        this.incidentMediaRepository = incidentMediaRepository;
    }

    @PostMapping(consumes = MediaType.MULTIPART_FORM_DATA_VALUE)
    @PreAuthorize("isAuthenticated()")
    public IncidentResponse create(
            @AuthenticationPrincipal User me,
            @Valid @RequestPart("data") IncidentCreateRequest req,
            @RequestPart(value = "files", required = false) List<MultipartFile> files
    ) {
        return service.create(me, req, files);
    }

    @GetMapping
    @PreAuthorize("isAuthenticated()")
    public List<IncidentResponse> getAll() {
        return service.getAllIncidents();
    }

    @GetMapping("/mine")
    @PreAuthorize("isAuthenticated()")
    public List<IncidentResponse> mine(@AuthenticationPrincipal User me) {
        return service.myIncidents(me);
    }

    @GetMapping("/{id}")
    @PreAuthorize("isAuthenticated()")
    public IncidentResponse getById(
            @PathVariable Long id,
            @AuthenticationPrincipal User me
    ) {
        return service.findById(id)
                .orElseThrow(() -> new ResponseStatusException(HttpStatus.NOT_FOUND, "Incident not found"));
    }

    @GetMapping("/{id}/media")
    public ResponseEntity<List<IncidentMediaResponse>> getMediaByIncidentId(@PathVariable Long id) {
        List<IncidentMediaResponse> list = incidentMediaRepository.findByIncidentId(id)
                .stream()
                .map(m -> new IncidentMediaResponse(m.getId(), m.getFileUrl(), m.getFileType(), m.getIncident().getId()))
                .toList();
        return ResponseEntity.ok(list);
    }

    // 🔹 [ADMIN/MANAGER] — toàn bộ sự cố
    @GetMapping("/all")
    @PreAuthorize("hasAnyRole('ADMIN', 'MANAGER')")
    public List<IncidentResponse> getAllForAdmin() {
        return service.getAllIncidentsForAdmin();
    }

    // 🔹 Thống kê cho dashboard
    @GetMapping("/stats")
    public Map<String, Long> countByStatus() {
        return service.countByStatus();
    }

    // 🔹 Lọc theo trạng thái
    @GetMapping("/status/{status}")
    public List<IncidentResponse> findByStatus(@PathVariable String status) {
        return service.findByStatus(IncidentStatus.valueOf(status.toUpperCase()));
    }


}
