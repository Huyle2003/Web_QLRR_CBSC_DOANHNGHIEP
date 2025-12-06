// ldh/sinhvien/webqlrr/models/Incidents/Services/IncidentAlertService.java
package ldh.sinhvien.webqlrr.models.Incidents.Services;

import ldh.sinhvien.webqlrr.models.Incidents.Entities.*;
import ldh.sinhvien.webqlrr.models.Incidents.IncidentStatus;
import ldh.sinhvien.webqlrr.models.Incidents.Repositories.*;
import lombok.RequiredArgsConstructor;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.time.LocalDateTime;
import java.util.Optional;

@Service
@RequiredArgsConstructor
public class IncidentAlertService {

    public static final String TYPE_UNACK = "UNACKNOWLEDGED_TIMEOUT";

    private final IncidentAlertRepository alertRepo;
    private final DepartmentAssignmentRepository deptAssignRepo;

    /** Tạo alert nếu chưa có, gán đúng department mới nhất của incident */
    @Transactional
    public void ensureUnackTimeoutAlert(Incident incident) {
        // đã có alert chưa clear? -> bỏ
        if (alertRepo.findByIncident_IdAndTypeAndClearedAtIsNull(incident.getId(), TYPE_UNACK).isPresent()) return;

        // bộ phận mới nhất
        Optional<DepartmentAssignment> latest = deptAssignRepo.findTopByIncident_IdOrderByAssignedAtDesc(incident.getId());
        if (latest.isEmpty()) return; // chưa xác định phòng ban thì thôi

        IncidentAlert alert = new IncidentAlert();
        alert.setIncident(incident);
        alert.setType(TYPE_UNACK);
        // set department (bổ sung setter nếu thiếu)
        // Entity IncidentAlert của bạn chưa có @Setter cho department -> thêm @Setter hoặc setter thủ công:
        // alert.setDepartment(latest.get().getDepartment());
        setDepartment(alert, latest.get().getDepartment());
        alert.setCreatedAt(LocalDateTime.now());
        alertRepo.save(alert);
    }

    /** Clear tất cả alert đang mở của incident (khi đã acknowledge) */
    @Transactional
    public void clearUnackAlertsForIncident(Long incidentId) {
        var list = alertRepo.findByIncident_IdAndClearedAtIsNull(incidentId);
        if (list.isEmpty()) return;
        LocalDateTime now = LocalDateTime.now();
        for (var a : list) {
            a.setClearedAt(now);
        }
        alertRepo.saveAll(list);
    }

    // helper vì IncidentAlert chưa có setter cho department
    private void setDepartment(IncidentAlert alert, Department dept) {
        try {
            var f = IncidentAlert.class.getDeclaredField("department");
            f.setAccessible(true);
            f.set(alert, dept);
        } catch (Exception ignore) {}
    }
}
