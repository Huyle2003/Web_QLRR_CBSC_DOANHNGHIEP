package ldh.sinhvien.webqlrr.Config;

import org.springframework.ai.chat.client.ChatClient;
import org.springframework.context.annotation.Bean;
import org.springframework.context.annotation.Configuration;

@Configuration
public class AiConfig {

    @Bean
    public ChatClient chatClient(ChatClient.Builder builder) {
        // Spring tự inject Builder này, bạn chỉ cần build ra ChatClient
        return builder.build();
    }
}