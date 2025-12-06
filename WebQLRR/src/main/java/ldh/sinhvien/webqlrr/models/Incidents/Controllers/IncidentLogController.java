package ldh.sinhvien.webqlrr.models.Incidents.Controllers;

import ldh.sinhvien.webqlrr.models.Incidents.Entities.User;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import ldh.sinhvien.webqlrr.models.Incidents.Dtos.IncidentLogResponse;
import ldh.sinhvien.webqlrr.models.Incidents.Entities.Incident;
import ldh.sinhvien.webqlrr.models.Incidents.Entities.IncidentLog;
import ldh.sinhvien.webqlrr.models.Incidents.IncidentStatus;
import ldh.sinhvien.webqlrr.models.Incidents.Services.IncidentLogService;
import ldh.sinhvien.webqlrr.models.Incidents.Services.IncidentService;
import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.security.core.annotation.AuthenticationPrincipal;
import org.springframework.web.bind.annotation.*;
import org.springframework.web.server.ResponseStatusException;

import java.util.List;
import java.util.Map;
import java.util.UUID;
import java.time.LocalDateTime;

@RestController
@RequestMapping("/v1/incidents")
public class IncidentLogController {
    private final IncidentLogService service;
    private final IncidentService incidentService;
    private static final Logger log = LoggerFactory.getLogger(IncidentLogController.class);

    public IncidentLogController(IncidentLogService service, IncidentService incidentService) {
        this.service = service;
        this.incidentService = incidentService;
    }

    @GetMapping("/{id}/logs")
    public List<IncidentLogResponse> getIncidentLogs(@PathVariable("id") Long id) {
        return service.getLogs(id);
    }


    @PatchMapping("/{id}/status")
    public ResponseEntity<?> updateStatus(
            @PathVariable Long id,
            @RequestBody Map<String, String> body,
            @AuthenticationPrincipal User actor
    ) {
        String statusStr = body.get("status");
        String note = body.getOrDefault("note", "");

        if (statusStr == null) {
            throw new ResponseStatusException(HttpStatus.BAD_REQUEST, "Missing status");
        }

        try {
            IncidentStatus newStatus = IncidentStatus.valueOf(statusStr.toUpperCase());

            // ✅ GỌI SERVICE CHUẨN (có log + notify)
            Incident updated = incidentService.updateStatus(id, newStatus, actor, note);

            return ResponseEntity.ok(Map.of(
                    "message", "Cập nhật trạng thái thành công",
                    "incidentId", updated.getId(),
                    "status", updated.getStatus().name()
            ));
        } catch (IllegalArgumentException e) {
            throw new ResponseStatusException(HttpStatus.BAD_REQUEST, "Invalid status value");
        } catch (RuntimeException ex) {
            throw new ResponseStatusException(HttpStatus.INTERNAL_SERVER_ERROR, ex.getMessage());
        }
    }


}