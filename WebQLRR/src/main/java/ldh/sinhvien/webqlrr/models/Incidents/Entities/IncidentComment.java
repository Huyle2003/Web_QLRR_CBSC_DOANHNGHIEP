package ldh.sinhvien.webqlrr.models.Incidents.Entities;


import jakarta.persistence.*;
import lombok.*;

import java.time.LocalDateTime;

@Entity
@Table(name = "incident_comments")
@Getter
@Setter
@NoArgsConstructor
@AllArgsConstructor
public class IncidentComment {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    @ManyToOne(fetch = FetchType.LAZY)
    private Incident incident; // chỉ giữ reference cho DB, không serialize

    @ManyToOne(fetch = FetchType.LAZY)
    private User author;

    private String content;
    private String fileUrl;
    private LocalDateTime createdAt = LocalDateTime.now();
}
