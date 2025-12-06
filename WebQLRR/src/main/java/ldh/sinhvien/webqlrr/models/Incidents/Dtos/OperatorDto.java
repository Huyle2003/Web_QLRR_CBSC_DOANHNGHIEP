package ldh.sinhvien.webqlrr.models.Incidents.Dtos;

public class OperatorDto {
    private Long id;
    private String fullName;
    private String email;

    public OperatorDto(Long id, String fullName, String email) {
        this.id = id;
        this.fullName = fullName;
        this.email = email;
    }

    // getter
    public Long getId() { return id; }
    public String getFullName() { return fullName; }
    public String getEmail() { return email; }
}
