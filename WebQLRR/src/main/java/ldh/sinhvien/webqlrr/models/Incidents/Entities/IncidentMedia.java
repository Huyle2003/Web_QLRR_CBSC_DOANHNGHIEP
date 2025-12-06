package ldh.sinhvien.webqlrr.models.Incidents.Entities;

import com.fasterxml.jackson.annotation.JsonIdentityInfo;
import com.fasterxml.jackson.annotation.ObjectIdGenerators;
import jakarta.persistence.*;
import lombok.Getter;
import lombok.Setter;

import java.time.LocalDateTime;

@Entity
@JsonIdentityInfo(generator = ObjectIdGenerators.PropertyGenerator.class, property = "id")
@Table(name = "incident_media")
public class IncidentMedia {
    // getters/setters
    @Getter
    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    @Setter
    @Getter
    @ManyToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "incident_id", nullable = false)
    private Incident incident;

    @Setter
    @Getter
    @Column(name = "file_url", nullable = false, length = 500)
    private String fileUrl;

    @Setter
    @Getter
    @Column(name = "file_type", nullable = false, length = 10)
    private String fileType; // IMAGE hoặc VIDEO

    @Column(name = "created_at", nullable = false)
    private LocalDateTime createdAt = LocalDateTime.now();

}
