package ldh.sinhvien.webqlrr.models.Incidents.Services;

import ldh.sinhvien.webqlrr.models.Incidents.Entities.Incident;
import ldh.sinhvien.webqlrr.models.Incidents.Entities.IncidentComment;
import ldh.sinhvien.webqlrr.models.Incidents.Entities.User;
import ldh.sinhvien.webqlrr.models.Incidents.IncidentStatus;
import ldh.sinhvien.webqlrr.models.Incidents.Repositories.IncidentCommentRepository;
import ldh.sinhvien.webqlrr.models.Incidents.Repositories.IncidentRepository;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import org.springframework.web.multipart.MultipartFile;

import java.io.File;
import java.io.IOException;
import java.time.LocalDateTime;
import java.util.List;

@Service
public class IncidentCommentService {

    private final IncidentRepository incidentRepository;
    private final IncidentCommentRepository commentRepository;
    private final NotificationService notificationService;

    public IncidentCommentService(
            IncidentRepository incidentRepository,
            IncidentCommentRepository commentRepository,
            NotificationService notificationService
    ) {
        this.incidentRepository = incidentRepository;
        this.commentRepository = commentRepository;
        this.notificationService = notificationService;
    }

    /**
     * 🔹 Thêm bình luận mới vào sự cố
     * Gửi thông báo cho tất cả người liên quan (trừ người bình luận)
     */
    @Transactional
    public IncidentComment addComment(Long incidentId, User author, String content, MultipartFile file) throws IOException {
        Incident incident = incidentRepository.findById(incidentId)
                .orElseThrow(() -> new RuntimeException("Sự cố không tồn tại"));

        IncidentComment comment = new IncidentComment();
        comment.setIncident(incident);
        comment.setAuthor(author);
        comment.setContent(content != null ? content : "");
        comment.setCreatedAt(LocalDateTime.now());

        // 🔸 Xử lý upload file (nếu có)
        if (file != null && !file.isEmpty()) {
            String folder = System.getProperty("user.dir") + "/uploads/";
            File dir = new File(folder);
            if (!dir.exists()) dir.mkdirs(); // tạo folder nếu chưa có

            String filename = System.currentTimeMillis() + "_" + file.getOriginalFilename();
            File dest = new File(dir, filename);
            file.transferTo(dest);
            comment.setFileUrl("/uploads/" + filename);
        }

        IncidentComment saved = commentRepository.save(comment);

        // 🔔 Gửi thông báo cho tất cả người liên quan (trừ người bình luận)
        notificationService.notifyIncidentUpdated(incident, incident.getStatus() != null
                ? incident.getStatus()
                : IncidentStatus.IN_PROGRESS, author);

        return saved;
    }

    /**
     * 🔹 Lấy danh sách comment của 1 sự cố
     */
    public List<IncidentComment> getComments(Long incidentId) {
        Incident incident = incidentRepository.findById(incidentId)
                .orElseThrow(() -> new RuntimeException("Sự cố không tồn tại"));
        return commentRepository.findByIncidentOrderByCreatedAtAsc(incident);
    }
}
