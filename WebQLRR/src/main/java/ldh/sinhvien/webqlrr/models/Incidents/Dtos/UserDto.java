package ldh.sinhvien.webqlrr.models.Incidents.Dtos;

public class UserDto {
    private final Long id;
    private final String username;
    private final String fullName;
    private final String email;
    private final String roleCode;
    public UserDto(Long id, String username, String fullName, String email, String roleCode) {
        this.id = id;
        this.username = username;
        this.fullName = fullName;
        this.email = email;
        this.roleCode = roleCode;

    }
    public Long getId() {
        return id;
    }
    public String getUsername() {
        return username;
    }
    public String getFullName() {
        return fullName;
    }
    public String getEmail() {
        return email;
    }
    public String getRoleCode() {
        return roleCode;
    }
}