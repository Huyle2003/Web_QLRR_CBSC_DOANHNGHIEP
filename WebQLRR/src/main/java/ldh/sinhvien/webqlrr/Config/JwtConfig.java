package ldh.sinhvien.webqlrr.Config;
import org.springframework.context.annotation.Configuration;
import org.springframework.beans.factory.annotation.Value;

@Configuration
public class JwtConfig {
    @Value("${jwt.secret}")
    private String secretKey;

    @Value("${jwt.expiration}")
    private Long expirationTime;

    public String getSecretKey() {
        return secretKey;
    }
    public Long getExpirationTime() {
        return expirationTime;
    }
}
