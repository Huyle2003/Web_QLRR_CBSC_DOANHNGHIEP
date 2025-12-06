package ldh.sinhvien.webqlrr.models.Incidents.Services;

import lombok.RequiredArgsConstructor;
import org.springframework.ai.chat.client.ChatClient;
import org.springframework.stereotype.Service;

@Service
@RequiredArgsConstructor
public class AiRiskEvaluatorService {
    private final ChatClient chatClient;

    public String predictSeverity(String title, String description) {
        String prompt = """
            Dựa trên tiêu đề và mô tả sự cố sau, hãy đánh giá mức độ rủi ro:
            - Nếu chỉ ảnh hưởng nhỏ, dễ khắc phục: LOW
            - Nếu có thể ảnh hưởng đến hoạt động nhưng kiểm soát được: MEDIUM
            - Nếu ảnh hưởng nghiêm trọng, nguy cơ cao: HIGH

            Trả về duy nhất một từ trong 3: LOW, MEDIUM hoặc HIGH.

            Tiêu đề: %s
            Mô tả: %s
            """.formatted(title, description);

        String reply = chatClient.prompt()
                .user(prompt)
                .call()
                .content();

        // Chuẩn hóa
        if (reply == null) return "MEDIUM";
        reply = reply.toUpperCase();
        if (reply.contains("LOW")) return "LOW";
        if (reply.contains("HIGH")) return "HIGH";
        return "MEDIUM";
    }
}
