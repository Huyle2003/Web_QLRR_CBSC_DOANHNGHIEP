package ldh.sinhvien.webqlrr.models.Incidents.Dtos;

import java.time.LocalDateTime;
import java.util.List;

public record IncidentResponse(
        Long id, String incidentCode, String title, String description,
        String severity, String status,
        Long categoryId, Long locationId,
        LocalDateTime createdAt,
        List<String> mediaUrls

) {}

