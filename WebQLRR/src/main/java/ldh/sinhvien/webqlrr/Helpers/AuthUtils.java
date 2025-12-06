package ldh.sinhvien.webqlrr.Helpers;

import ldh.sinhvien.webqlrr.models.Incidents.Entities.User;
import org.springframework.security.core.Authentication;
import org.springframework.security.core.context.SecurityContextHolder;
import org.springframework.stereotype.Component;

@Component
public class AuthUtils {
    public Long currentUserIdOrThrow() {
        Authentication auth = SecurityContextHolder.getContext().getAuthentication();
        if (auth == null) throw new RuntimeException("Unauthenticated");
        Object principal = auth.getPrincipal();
        if (principal instanceof User u) return u.getId();
        // nếu bạn dùng UserDetails tuỳ biến, map tương ứng ở đây
        throw new RuntimeException("Invalid principal");
    }
}
