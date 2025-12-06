package ldh.sinhvien.webqlrr.models.Incidents;

public enum IncidentStatus {
    NEW,                // Mới tạo - nhân viên vừa báo cáo
    ASSIGNED_TO_DEPT,   // Quản lý đã chuyển cho bộ phận xử lý
    AWAITING_ACCEPTANCE,// Chờ người xử lý nhận nhiệm vụ
    IN_PROGRESS,        // Người xử lý đã nhận nhiệm vụ và đang xử lý
    RESOLVED,           // Đã xử lý xong, chờ xác nhận
    CLOSED,             // Quản lý xác nhận đóng sự cố
    REJECTED            // Bị từ chối / không hợp lệ
}

