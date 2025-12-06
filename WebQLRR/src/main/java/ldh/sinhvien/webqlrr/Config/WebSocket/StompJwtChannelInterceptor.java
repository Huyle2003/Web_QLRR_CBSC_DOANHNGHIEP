package ldh.sinhvien.webqlrr.Config.WebSocket;

import io.jsonwebtoken.Claims;
import ldh.sinhvien.webqlrr.Services.JwtService;
import ldh.sinhvien.webqlrr.models.Incidents.Entities.User;
import ldh.sinhvien.webqlrr.models.Incidents.Repositories.UserRepository;
import lombok.RequiredArgsConstructor;
import org.springframework.messaging.Message;
import org.springframework.messaging.MessageChannel;
import org.springframework.messaging.simp.stomp.StompCommand;
import org.springframework.messaging.simp.stomp.StompHeaderAccessor;
import org.springframework.messaging.support.ChannelInterceptor;
import org.springframework.security.authentication.UsernamePasswordAuthenticationToken;
import org.springframework.security.core.authority.SimpleGrantedAuthority;
import org.springframework.stereotype.Component;

import java.security.Principal;
import java.util.List;

@Component
@RequiredArgsConstructor
public class StompJwtChannelInterceptor implements ChannelInterceptor {

    private final JwtService jwtService;
    private final UserRepository userRepository;

    @Override
    public Message<?> preSend(Message<?> message, MessageChannel channel) {
        StompHeaderAccessor acc = StompHeaderAccessor.wrap(message);
        if (StompCommand.CONNECT.equals(acc.getCommand())) {
            String auth = acc.getFirstNativeHeader("Authorization");
            if (auth != null && auth.startsWith("Bearer ")) {
                String token = auth.substring(7);
                if (jwtService.isTokenValid(token)) {
                    Claims claims = jwtService.parseClaims(token);
                    String email = claims.get("email", String.class);
                    String role  = claims.get("role", String.class);

                    User user = userRepository.findByEmail(email)
                            .orElseThrow(() -> new RuntimeException("User not found"));

                    // 👇 DÙNG userId LÀM PRINCIPAL NAME cho /user/**
                    String principalName = String.valueOf(user.getId());
                    Principal principal = new UsernamePasswordAuthenticationToken(
                            principalName, // principal name
                            null,
                            List.of(new SimpleGrantedAuthority("ROLE_" + role))
                    );
                    acc.setUser(principal);
                }
            }
        }
        return message;
    }
}
