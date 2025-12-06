package ldh.sinhvien.webqlrr.models.Incidents.Dtos;

import lombok.Data;

import java.time.LocalDateTime;
import java.util.List;

@Data
public class AssignRequest {
    private List<Long> assigneeIds;
    private String dueAt; // nhận string trước
    private String note;


    public LocalDateTime getDueAtAsLocalDateTime() {
        return dueAt != null ? LocalDateTime.parse(dueAt) : null;
    }
}

