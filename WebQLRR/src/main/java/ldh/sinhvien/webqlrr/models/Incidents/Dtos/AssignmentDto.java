package ldh.sinhvien.webqlrr.models.Incidents.Dtos;

import lombok.Data;

@Data
public class AssignmentDto {
    private Long id;
    private IncidentDto incident;
    private String dueAt;
    private String note;
    private String acknowledgedAt;
    @Data
    public static class IncidentDto {
        private Long id;
        private String code;
        private String title;
        private String status;
    }
}
