package ldh.sinhvien.webqlrr.models.Incidents.Entities;

import jakarta.persistence.*;
import ldh.sinhvien.webqlrr.models.Incidents.SupportStatus;
import lombok.Data;

import java.time.LocalDateTime;

@Entity
@Table(name = "support_requests")
@Data
public class SupportRequest {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    @ManyToOne
    @JoinColumn(name = "incident_id")
    private Incident incident;

    @ManyToOne
    @JoinColumn(name = "requested_by")
    private User requestedBy;

    @ManyToOne
    @JoinColumn(name = "department_id")
    private Department department;

    private String message;

    @Enumerated(EnumType.STRING)
    private SupportStatus status = SupportStatus.PENDING;

    private LocalDateTime createdAt = LocalDateTime.now();

    // ✨ Thêm 2 field mới phục vụ việc duyệt yêu cầu
    @ManyToOne
    @JoinColumn(name = "approved_by_id")
    private User approvedBy;

    private LocalDateTime approvedAt;

    @ManyToOne
    @JoinColumn(name = "rejected_by_id")
    private User rejectedBy;

    private LocalDateTime rejectedAt;

    private String rejectReason;

}
