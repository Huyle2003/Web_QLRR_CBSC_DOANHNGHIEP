package ldh.sinhvien.webqlrr.models.Incidents.Entities;

import com.fasterxml.jackson.annotation.JsonIdentityInfo;
import com.fasterxml.jackson.annotation.JsonIgnoreProperties;
import com.fasterxml.jackson.annotation.ObjectIdGenerators;
import jakarta.persistence.*;
import ldh.sinhvien.webqlrr.models.Incidents.Severity;
import ldh.sinhvien.webqlrr.models.Incidents.IncidentStatus;

import java.time.LocalDateTime;
import java.util.List;
@JsonIgnoreProperties({"hibernateLazyInitializer", "handler"})
@Entity
@JsonIdentityInfo(generator = ObjectIdGenerators.PropertyGenerator.class, property = "id")
@Table(name = "incidents")
public class Incident {
    @Id @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    @Column(name="incident_code", unique=true, nullable=false, length=30)
    private String incidentCode;

    @Column(nullable=false, length=200)
    private String title;

    @Column(columnDefinition="text")
    private String description;

    @Enumerated(EnumType.STRING)
    @Column(nullable=false, length=10)
    private Severity severity = Severity.MEDIUM;

    @Enumerated(EnumType.STRING)
    @Column(nullable=false, length=15)
    private IncidentStatus status = IncidentStatus.NEW;

    @ManyToOne(fetch = FetchType.LAZY) @JoinColumn(name="reporter_id", nullable=false)
    private User reporter;
    @OneToMany(mappedBy = "incident", cascade = CascadeType.ALL, fetch = FetchType.LAZY)
    private List<IncidentMedia> mediaList;


    @Column(name="category_id") private Long categoryId;
    @Column(name="location_id") private Long locationId;

    @Column(name="created_at", nullable=false) private LocalDateTime createdAt = LocalDateTime.now();
    @Column(name="updated_at", nullable=false) private LocalDateTime updatedAt = LocalDateTime.now();

    @PreUpdate public void onUpdate(){ this.updatedAt = LocalDateTime.now(); }

    // getters/setters (tối thiểu)
    public Long getId(){ return id; }
    public void setId(Long id){ this.id = id; }
    public String getIncidentCode(){ return incidentCode; }
    public void setIncidentCode(String incidentCode){ this.incidentCode = incidentCode; }
    public String getTitle(){ return title; }
    public void setTitle(String title){ this.title = title; }
    public String getDescription(){ return description; }
    public void setDescription(String description){ this.description = description; }
    public Severity getSeverity(){ return severity; }
    public void setSeverity(Severity severity){ this.severity = severity; }
    public IncidentStatus getStatus(){ return status; }
    public void setStatus(IncidentStatus status){ this.status = status; }
    public User getReporter(){ return reporter; }
    public void setReporter(User reporter){ this.reporter = reporter; }
    public Long getCategoryId(){ return categoryId; }
    public void setCategoryId(Long categoryId){ this.categoryId = categoryId; }
    public Long getLocationId(){ return locationId; }
    public void setLocationId(Long locationId){ this.locationId = locationId; }
    public LocalDateTime getCreatedAt(){ return createdAt; }
    public void setCreatedAt(LocalDateTime createdAt){ this.createdAt = createdAt; }
    public LocalDateTime getUpdatedAt(){ return updatedAt; }
    public void setUpdatedAt(LocalDateTime updatedAt){ this.updatedAt = updatedAt;}

    public List<IncidentMedia> getMediaList() { return mediaList; }
    public void setMediaList(List<IncidentMedia> mediaList) { this.mediaList = mediaList; }

}