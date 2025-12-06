package ldh.sinhvien.webqlrr.models.Incidents.Services;

import ldh.sinhvien.webqlrr.models.Incidents.Dtos.LoginRequest;
import ldh.sinhvien.webqlrr.models.Incidents.Dtos.LoginResponse;
import ldh.sinhvien.webqlrr.models.Incidents.Dtos.UserDto;
import ldh.sinhvien.webqlrr.models.Incidents.Entities.User;
import ldh.sinhvien.webqlrr.models.Incidents.Repositories.UserRepository;
import org.springframework.security.crypto.password.PasswordEncoder;
import org.springframework.stereotype.Service;
import ldh.sinhvien.webqlrr.Services.JwtService;

/**
 * Service class for handling user-related operations.
 */
@Service
public class UserService implements UserInterface {

    private final UserRepository userRepo;
    private final PasswordEncoder encoder;
    private final JwtService jwtService;

    /**
     * Constructor for initializing the service with required dependencies.
     *
     * @param userRepo    Repository for user data access.
     * @param encoder     Password encoder for secure password storage.
     * @param jwtService  Service for generating and verifying JWT tokens.
     */
    public UserService(UserRepository userRepo, PasswordEncoder encoder, JwtService jwtService) {
        this.userRepo = userRepo;
        this.encoder = encoder;
        this.jwtService = jwtService;
    }

    /**
     * Authenticates a user based on the provided login request.
     *
     * @param request Login request containing email and password.
     * @return Login response containing JWT token and user details.
     */
    @Override
    public LoginResponse authencate(LoginRequest request) {
        // Find user by email, throw exception if not found
        User u = userRepo.findByEmail(request.getEmail())
                .orElseThrow(() -> new RuntimeException("Sai email hoặc mật khẩu"));

        // Verify password, throw exception if incorrect
        if (!encoder.matches(request.getPassword(), u.getPasswordHash())) {
            throw new RuntimeException("Sai email hoặc mật khẩu");
        }

        // Lấy roleCode từ user (nếu có)
        String roleCode = (u.getRole() != null) ? u.getRole().getCode() : "USER";

        // Generate JWT token (HS512) cho user, kèm email và role
        String token = jwtService.generateToken(u.getId(), u.getEmail(), roleCode);

        // Tạo UserDto để trả về client
        UserDto dto = new UserDto(
                u.getId(),
                u.getUsername(),
                u.getFullName(),
                u.getEmail(),
                roleCode
        );

        // Trả về response gồm token + thông tin user
        return new LoginResponse(token, dto);
    }
}
