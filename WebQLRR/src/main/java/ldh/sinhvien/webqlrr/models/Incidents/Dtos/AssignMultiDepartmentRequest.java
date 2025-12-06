package ldh.sinhvien.webqlrr.models.Incidents.Dtos;
import lombok.Data;
import java.util.List;

@Data
public class AssignMultiDepartmentRequest {
    private Long incidentId;            // Sự cố được giao
    private List<Long> departmentIds;   // Danh sách ID phòng ban
    private Long userId;                // Người giao
    private String note;                // Ghi chú chung
}

