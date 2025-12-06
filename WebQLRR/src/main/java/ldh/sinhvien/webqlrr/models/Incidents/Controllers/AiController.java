package ldh.sinhvien.webqlrr.models.Incidents.Controllers;

import ldh.sinhvien.webqlrr.models.Incidents.Services.AiRiskEvaluatorService;
import lombok.RequiredArgsConstructor;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

import java.util.Map;

@RestController
@RequestMapping("/v1/ai")
@RequiredArgsConstructor
public class AiController {
    private final AiRiskEvaluatorService aiService;

    @PostMapping("/predict-severity")
    public Map<String, String> predictSeverity(@RequestBody Map<String, String> payload) {
        String title = payload.get("title");
        String desc = payload.get("description");
        String severity = aiService.predictSeverity(title, desc);
        return Map.of("severity", severity);
    }
}

