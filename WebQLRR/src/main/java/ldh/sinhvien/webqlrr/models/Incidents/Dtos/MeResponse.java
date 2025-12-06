// ldh/sinhvien/webqlrr/models/Incidents/Dtos/MeResponse.java
package ldh.sinhvien.webqlrr.models.Incidents.Dtos;

public record MeResponse(
        Long id,
        String username,
        String fullName,
        String email,
        String roleCode,
        Long departmentId,
        String departmentName


)

{}

