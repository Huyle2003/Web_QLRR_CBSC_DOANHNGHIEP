package ldh.sinhvien.webqlrr.models.Incidents.Dtos;

import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.NotNull;
import lombok.AllArgsConstructor;
import lombok.Data;
import lombok.NoArgsConstructor;
import org.springframework.web.multipart.MultipartFile;

import java.util.List;

@AllArgsConstructor
@NoArgsConstructor
@Data
public class IncidentCreateRequest {
    private String title;
    private String description;
    private String severity;
    private Long categoryId;
    private Long locationId;

    // getters/setters
    public String getTitle(){ return title; }
    public void setTitle(String title){ this.title = title; }
    public String getDescription(){ return description; }
    public void setDescription(String description){ this.description = description; }
    public String getSeverity(){ return severity; }
    public void setSeverity(String severity){ this.severity = severity; }
    public Long getCategoryId(){ return categoryId; }
    public void setCategoryId(Long categoryId){ this.categoryId = categoryId; }
    public Long getLocationId(){ return locationId; }
    public void setLocationId(Long locationId){ this.locationId = locationId; }

}

