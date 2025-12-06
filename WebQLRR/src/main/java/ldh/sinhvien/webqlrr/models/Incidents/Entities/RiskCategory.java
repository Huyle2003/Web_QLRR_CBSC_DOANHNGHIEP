package ldh.sinhvien.webqlrr.models.Incidents.Entities;

import jakarta.persistence.*;

@Entity
@Table(name = "risk_categories")
public class RiskCategory {
    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    @Column(nullable=false, length=120) private String name;
    @Column(columnDefinition="text") private String description;

    // getters/setters
    public Long getId(){ return id; }
    public void setId(Long id){ this.id = id; }
    public String getName(){ return name; }
    public void setName(String name){ this.name = name; }
    public String getDescription(){ return description; }
    public void setDescription(String description){ this.description = description; }
}
