package ldh.sinhvien.webqlrr.models.Incidents.Dtos;

import lombok.AllArgsConstructor;
import lombok.Data;
import lombok.NoArgsConstructor;

import java.time.LocalDateTime;

@Data
@NoArgsConstructor
@AllArgsConstructor
public class CommentResponse {
    private Long id;
    private String authorName;
    private String text;   // map từ IncidentComment.content
    private String fileUrl;
    private LocalDateTime createdAt;
}

