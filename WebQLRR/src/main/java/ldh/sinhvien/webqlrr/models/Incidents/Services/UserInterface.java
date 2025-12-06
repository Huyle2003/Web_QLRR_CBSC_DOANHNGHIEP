package ldh.sinhvien.webqlrr.models.Incidents.Services;
import ldh.sinhvien.webqlrr.models.Incidents.Dtos.LoginRequest;
import ldh.sinhvien.webqlrr.models.Incidents.Dtos.LoginResponse;
public interface UserInterface {
    LoginResponse authencate(LoginRequest request);

}
