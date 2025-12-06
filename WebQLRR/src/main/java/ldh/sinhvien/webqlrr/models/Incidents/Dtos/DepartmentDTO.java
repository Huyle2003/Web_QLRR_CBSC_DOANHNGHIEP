package ldh.sinhvien.webqlrr.models.Incidents.Dtos;


public class DepartmentDTO {

    private Long id;
    private String name;
    private String description;
    private Long managerId;
    private String managerName;

    public DepartmentDTO() {}

    public DepartmentDTO(Long id, String name, String description, Long managerId, String managerName) {
        this.id = id;
        this.name = name;
        this.description = description;
        this.managerId = managerId;
        this.managerName = managerName;
    }

    // Getters và setters
    public Long getId() { return id; }
    public void setId(Long id) { this.id = id; }

    public String getName() { return name; }
    public void setName(String name) { this.name = name; }

    public String getDescription() { return description; }
    public void setDescription(String description) { this.description = description; }

    public Long getManagerId() { return managerId; }
    public void setManagerId(Long managerId) { this.managerId = managerId; }

    public String getManagerName() { return managerName; }
    public void setManagerName(String managerName) { this.managerName = managerName; }
}

