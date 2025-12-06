package ldh.sinhvien.webqlrr.models.Incidents.Controllers;

import ldh.sinhvien.webqlrr.Services.JwtService;
import ldh.sinhvien.webqlrr.models.Incidents.Dtos.CommentResponse;
import ldh.sinhvien.webqlrr.models.Incidents.Entities.IncidentComment;
import ldh.sinhvien.webqlrr.models.Incidents.Entities.User;
import ldh.sinhvien.webqlrr.models.Incidents.Services.IncidentCommentService;
import org.springframework.security.core.annotation.AuthenticationPrincipal;
import org.springframework.web.bind.annotation.*;
import org.springframework.web.multipart.MultipartFile;

import java.util.List;
import java.util.stream.Collectors;

@RestController
@RequestMapping("/v1/incidents")
public class IncidentCommentController {

    private final IncidentCommentService commentService;

    public IncidentCommentController(IncidentCommentService commentService) {
        this.commentService = commentService;
    }

    @PostMapping("/{id}/comments")
    public CommentResponse addComment(@PathVariable Long id,
                                      @AuthenticationPrincipal User me,
                                      @RequestParam(required = false) String content,
                                      @RequestParam(required = false) MultipartFile file) throws Exception {
        IncidentComment comment = commentService.addComment(id, me, content, file);
        return new CommentResponse(
                comment.getId(),
                comment.getAuthor().getFullName(),
                comment.getContent(),
                comment.getFileUrl(),
                comment.getCreatedAt()
        );
    }

    @GetMapping("/{id}/comments")
    public List<CommentResponse> getComments(@PathVariable Long id) {
        return commentService.getComments(id).stream()
                .map(c -> new CommentResponse(
                        c.getId(),
                        c.getAuthor().getFullName(),
                        c.getContent(),  // map sang text
                        c.getFileUrl(),
                        c.getCreatedAt()
                ))
                .collect(Collectors.toList());
    }

}
