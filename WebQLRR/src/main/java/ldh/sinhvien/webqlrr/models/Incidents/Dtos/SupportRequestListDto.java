package ldh.sinhvien.webqlrr.models.Incidents.Dtos;


import ldh.sinhvien.webqlrr.models.Incidents.Entities.SupportRequest;
import lombok.Data;

@Data
public class SupportRequestListDto {
    private Long id;
    private Long incidentId;
    private String incidentCode;
    private String title;
    private String requesterName;
    private String message;
    private String status;
    private String createdAt;



}
