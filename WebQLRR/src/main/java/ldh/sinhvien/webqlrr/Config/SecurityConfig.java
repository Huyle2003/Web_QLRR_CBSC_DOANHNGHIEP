package ldh.sinhvien.webqlrr.Config;

import org.springframework.context.annotation.Bean;
import org.springframework.context.annotation.Configuration;
import org.springframework.http.HttpMethod;
import org.springframework.security.authentication.AuthenticationManager;
import org.springframework.security.config.annotation.authentication.configuration.AuthenticationConfiguration;
import org.springframework.security.config.annotation.method.configuration.EnableMethodSecurity;
import org.springframework.security.config.annotation.web.builders.HttpSecurity;
import org.springframework.security.config.annotation.web.configuration.EnableWebSecurity;
import org.springframework.security.config.http.SessionCreationPolicy;
import org.springframework.security.crypto.password.PasswordEncoder;
import org.springframework.security.web.SecurityFilterChain;
import org.springframework.security.web.authentication.UsernamePasswordAuthenticationFilter;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.RequestMapping;

import java.util.List;

@Configuration
@EnableWebSecurity
@EnableMethodSecurity(prePostEnabled = true)
public class SecurityConfig {

    private final JwtAuthenticationFilter jwtAuthenticationFilter;

    public SecurityConfig(JwtAuthenticationFilter jwtAuthenticationFilter) {
        this.jwtAuthenticationFilter = jwtAuthenticationFilter;
    }

    @Bean
    public SecurityFilterChain securityFilterChain(HttpSecurity http) throws Exception {
        http
                .cors(cors -> cors.configurationSource(request -> {
                    var cfg = new org.springframework.web.cors.CorsConfiguration();
                    cfg.setAllowedOrigins(List.of("http://localhost:4200"));
                    cfg.setAllowedMethods(List.of("GET","POST","PUT","DELETE","PATCH","OPTIONS"));
                    cfg.setAllowedHeaders(List.of("Authorization","Content-Type"));
                    cfg.setAllowCredentials(true);
                    cfg.addExposedHeader("Authorization");
                    return cfg;
                }))
                .csrf(csrf -> csrf.disable())
                .sessionManagement(sm -> sm.sessionCreationPolicy(SessionCreationPolicy.STATELESS))
                .authorizeHttpRequests(auth -> auth
                        .requestMatchers(
                                "/v3/api-docs/**",
                                "/swagger-ui/**",
                                "/swagger-ui.html"
                        ).permitAll()
                        // OPTIONS cho preflight
                        .requestMatchers(HttpMethod.OPTIONS, "/**").permitAll()
                        // public
                        .requestMatchers("/error/**", "/uploads/**", "/v1/auth/**").permitAll()
                        // yêu cầu login
                        .requestMatchers("/v1/auth/me").authenticated()
                        .requestMatchers("/v1/catalog/**").authenticated()
                        .requestMatchers("/v1/incidents/**").authenticated()
                        .requestMatchers("/v1/departments/**").authenticated()
                        .requestMatchers("/v1/department-assignments/**").authenticated()
                        .requestMatchers("/v1/incidents/*/assign").authenticated()
                        .requestMatchers("/v1/status/**").authenticated()
                        .requestMatchers("/v1/notifications/**").authenticated()
                        .requestMatchers("/v1/department-assignments/list-by-incidents").authenticated()
                        .requestMatchers("/v1/alerts/**").authenticated()
                        .requestMatchers("/v1/ai/**").authenticated()
                        .requestMatchers("/v1/support/**").authenticated()
                        .requestMatchers("/ws/**").permitAll()
                        .anyRequest().denyAll()
                )
                .anonymous(anonymous -> anonymous.disable())  // 👈 tắt anonymous
                .addFilterBefore(jwtAuthenticationFilter, UsernamePasswordAuthenticationFilter.class);
        return http.build();
    }

    @Bean
    public PasswordEncoder passwordEncoder() {
        return org.springframework.security.crypto.factory.PasswordEncoderFactories.createDelegatingPasswordEncoder();
    }

    @Bean
    public AuthenticationManager authenticationManager(AuthenticationConfiguration config) throws Exception {
        return config.getAuthenticationManager();
    }
}
