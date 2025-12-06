package ldh.sinhvien.webqlrr.models.Incidents.Dtos;

import java.time.LocalDateTime;

public class IncidentLogResponse {
    private String message;
    private String type;
    private LocalDateTime createdAt;

    public IncidentLogResponse(String message, String type, LocalDateTime createdAt) {
        this.message = message;
        this.type = type;
        this.createdAt = createdAt;
    }

    public String getMessage() { return message; }
    public String getType() { return type; }
    public LocalDateTime getCreatedAt() { return createdAt; }
}
