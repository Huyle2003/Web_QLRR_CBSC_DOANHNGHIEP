package ldh.sinhvien.webqlrr.models.Incidents.Services;

import ldh.sinhvien.webqlrr.models.Incidents.Dtos.IncidentCreateRequest;
import ldh.sinhvien.webqlrr.models.Incidents.Dtos.IncidentResponse;
import ldh.sinhvien.webqlrr.Helpers.CodeGenerator;
import ldh.sinhvien.webqlrr.models.Incidents.Entities.*;
import ldh.sinhvien.webqlrr.models.Incidents.Repositories.*;
import ldh.sinhvien.webqlrr.models.Incidents.Severity;
import ldh.sinhvien.webqlrr.models.Incidents.IncidentStatus;
import lombok.RequiredArgsConstructor;
import org.springframework.messaging.simp.SimpMessagingTemplate;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import org.springframework.web.multipart.MultipartFile;

import java.io.IOException;
import java.nio.file.*;
import java.time.Instant;
import java.time.LocalDateTime;
import java.util.List;
import java.util.Map;
import java.util.Optional;
import java.util.stream.Collectors;

@Service
@RequiredArgsConstructor
public class IncidentService {

    private final IncidentRepository repo;
    private final IncidentMediaRepository mediaRepo;
    private final IncidentLogRepository logRepo;
    private final UserRepository userRepo;
    private final NotificationService notificationService;
    private final SimpMessagingTemplate broker;
    private final AiRiskEvaluatorService aiRiskEvaluatorService;

    // =========================
    // 🔹 TẠO SỰ CỐ MỚI
    // =========================
    @Transactional
    public IncidentResponse create(User reporter, IncidentCreateRequest req, List<MultipartFile> files) {
        Severity sev;
        if (req.getSeverity() == null || req.getSeverity().isBlank()) {
            String aiResult = aiRiskEvaluatorService.predictSeverity(req.getTitle(), req.getDescription());
            sev = Severity.valueOf(aiResult);
        } else {
            sev = Severity.valueOf(req.getSeverity().toUpperCase());
        }


        // Tạo mã sự cố
        String code;
        do { code = CodeGenerator.nextIncidentCode(); }
        while (repo.existsByIncidentCode(code));

        // Lưu sự cố
        Incident inc = new Incident();
        inc.setIncidentCode(code);
        inc.setTitle(req.getTitle());
        inc.setDescription(req.getDescription());
        inc.setSeverity(sev);
        inc.setReporter(reporter);
        inc.setCategoryId(req.getCategoryId());
        inc.setLocationId(req.getLocationId());
        inc.setStatus(IncidentStatus.NEW);
        inc.setCreatedAt(LocalDateTime.now());
        repo.save(inc);

        // === 🔔 GỬI THÔNG BÁO CHO MANAGER ===
        notificationService.notifyIncidentCreated(inc);

        // === 📸 XỬ LÝ FILE ẢNH ===
        if (files != null && !files.isEmpty()) {
            Path uploadDir = Paths.get("uploads");
            try {
                if (!Files.exists(uploadDir)) Files.createDirectories(uploadDir);
                for (MultipartFile f : files) {
                    if (f.isEmpty()) continue;
                    String fileName = System.currentTimeMillis() + "_" + f.getOriginalFilename();
                    Path dest = uploadDir.resolve(fileName);
                    Files.copy(f.getInputStream(), dest, StandardCopyOption.REPLACE_EXISTING);

                    IncidentMedia media = new IncidentMedia();
                    media.setIncident(inc);
                    media.setFileUrl("/uploads/" + fileName);
                    media.setFileType("IMAGE");
                    mediaRepo.save(media);
                }
            } catch (IOException e) {
                throw new RuntimeException("Không thể lưu file ảnh", e);
            }
            var realtime = Map.of(
                    "type", "INCIDENT_CREATED",
                    "data", Map.of(
                            "id",            inc.getId(),
                            "incidentCode",  inc.getIncidentCode(),
                            "title",         inc.getTitle(),
                            "severity",      inc.getSeverity().name(),
                            "status",        inc.getStatus().name(),
                            "categoryId",    inc.getCategoryId(),
                            "locationId",    inc.getLocationId(),
                            "createdAt",     inc.getCreatedAt()
                    )
            );
            broker.convertAndSend("/topic/incidents", realtime);
        }

        // === 📝 GHI LOG KHI TẠO SỰ CỐ ===
        IncidentLog log = new IncidentLog();
        log.setIncident(inc);
        log.setActor(reporter);
        log.setAction("CREATED");
        log.setNewStatus(inc.getStatus().name());
        log.setNote("Sự cố được tạo với mức độ " + inc.getSeverity().name());
        log.setCreatedAt(LocalDateTime.now());
        logRepo.save(log);

        // === 🔁 TRẢ VỀ RESPONSE ===
        return new IncidentResponse(
                inc.getId(),
                inc.getIncidentCode(),
                inc.getTitle(),
                inc.getDescription(),
                inc.getSeverity().name(),
                inc.getStatus().name(),
                inc.getCategoryId(),
                inc.getLocationId(),
                inc.getCreatedAt(),
                mediaRepo.findByIncidentId(inc.getId())
                        .stream()
                        .map(IncidentMedia::getFileUrl)
                        .toList()
        );
    }

    // =========================
    // 🔹 CẬP NHẬT TRẠNG THÁI SỰ CỐ
    // =========================
    @Transactional
    public Incident updateStatus(Long id, IncidentStatus newStatus, User actor, String note) {
        Incident inc = repo.findById(id)
                .orElseThrow(() -> new RuntimeException("Không tìm thấy sự cố #" + id));

        inc.setStatus(newStatus);
        inc.setUpdatedAt(LocalDateTime.now());
        repo.save(inc);

        switch (newStatus) {
            case RESOLVED -> notificationService.notifyResolved(inc, actor);
            case REJECTED -> notificationService.notifyRejected(inc, actor); // ✅ Thông báo cho người báo cáo
            case CLOSED -> notificationService.notifyClosed(inc, actor);
            default -> notificationService.notifyIncidentUpdated(inc, newStatus, actor);
        }

        // Nếu trạng thái là RESOLVED thì gửi riêng cho người báo cáo
        if (newStatus == IncidentStatus.RESOLVED) {
            notificationService.notifyResolved(inc, actor);
        }

        // Ghi log thay đổi trạng thái
        IncidentLog log = new IncidentLog();
        log.setIncident(inc);
        log.setActor(actor);
        log.setAction("UPDATE_STATUS");
        log.setNewStatus(newStatus.name());
        log.setNote(note);
        inc.setCreatedAt(LocalDateTime.now());
        logRepo.save(log);

        return inc;
    }


    // =========================
    // 🔹 LẤY DANH SÁCH SỰ CỐ CỦA USER
    // =========================
    public List<IncidentResponse> myIncidents(User me) {
        return repo.findByReporterOrderByCreatedAtDesc(me)
                .stream()
                .map(this::toResponse)
                .toList();
    }

    // 🔹 LẤY TOÀN BỘ SỰ CỐ
    public List<IncidentResponse> getAllIncidents() {
        return repo.findAllByOrderByCreatedAtDesc()
                .stream()
                .map(this::toResponse)
                .toList();
    }

    // 🔹 Toàn bộ sự cố (cho admin/manager)
    public List<IncidentResponse> getAllIncidentsForAdmin() {
        return repo.findAllByOrderByCreatedAtDesc()
                .stream()
                .map(this::toResponse)
                .toList();
    }

    // =========================
// 🔹 THỐNG KÊ SỰ CỐ THEO TRẠNG THÁI
// =========================
    public Map<String, Long> countByStatus() {
        List<Object[]> results = repo.countByStatus();
        return results.stream()
                .collect(Collectors.toMap(
                        r -> ((IncidentStatus) r[0]).name(),
                        r -> (Long) r[1]
                ));
    }

    // 🔹 LẤY SỰ CỐ THEO TRẠNG THÁI
    public List<IncidentResponse> findByStatus(IncidentStatus status) {
        return repo.findByStatusOrderByCreatedAtDesc(status)
                .stream()
                .map(this::toResponse)
                .toList();
    }



    // 🔹 TÌM THEO ID
    public Optional<IncidentResponse> findById(Long id) {
        return repo.findById(id).map(this::toResponse);
    }

    // 🔹 CHUYỂN ENTITY → DTO
    private IncidentResponse toResponse(Incident inc) {
        List<String> mediaUrls = mediaRepo.findByIncidentId(inc.getId())
                .stream()
                .map(IncidentMedia::getFileUrl)
                .toList();

        return new IncidentResponse(
                inc.getId(),
                inc.getIncidentCode(),
                inc.getTitle(),
                inc.getDescription(),
                inc.getSeverity().name(),
                inc.getStatus().name(),
                inc.getCategoryId(),
                inc.getLocationId(),
                inc.getCreatedAt(),
                mediaUrls
        );
    }

    // =========================
    // 🔹 TIỆN ÍCH KHÁC
    // =========================
    public List<IncidentMedia> getMediaByIncidentId(Long id) {
        Incident inc = repo.findById(id)
                .orElseThrow(() -> new RuntimeException("Incident not found"));
        return mediaRepo.findByIncidentId(inc.getId());
    }

    public Incident save(Incident incident) {
        return repo.save(incident);
    }

    public Incident getById(Long id) {
        return repo.findById(id)
                .orElseThrow(() -> new RuntimeException("Incident not found"));
    }

    public Optional<Incident> findEntityById(Long id) {
        return repo.findById(id);
    }

}
