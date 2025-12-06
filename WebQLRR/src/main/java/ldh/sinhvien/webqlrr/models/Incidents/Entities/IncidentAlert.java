package ldh.sinhvien.webqlrr.models.Incidents.Entities;

import jakarta.persistence.*;
import lombok.Setter;

import java.time.LocalDateTime;

@Entity
@Table(name = "incident_alerts")
public class IncidentAlert {
    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    @Setter
    @ManyToOne
    @JoinColumn(name = "incident_id", nullable = false)
    private Incident incident;

    @ManyToOne
    @JoinColumn(name = "department_id", nullable = false)
    private Department department;

    @Setter
    @Column(nullable = false)
    private String type; // UNACKNOWLEDGED_TIMEOUT

    @Setter
    @Column(nullable = false)
    private LocalDateTime createdAt = LocalDateTime.now();

    @Setter
    private LocalDateTime clearedAt;

    public Long getId() {
        return id;
    }
    public Incident getIncident() {
        return incident;
    }

    public Department getDepartment() {
        return department;
    }

    public String getType() {
        return type;
    }

    public LocalDateTime getCreatedAt() {
        return createdAt;
    }

    public LocalDateTime getClearedAt() {
        return clearedAt;
    }

}
