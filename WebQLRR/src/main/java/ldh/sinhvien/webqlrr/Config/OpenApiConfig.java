package ldh.sinhvien.webqlrr.Config;

import io.swagger.v3.oas.models.Components;
import io.swagger.v3.oas.models.OpenAPI;
import io.swagger.v3.oas.models.info.Info;
import io.swagger.v3.oas.models.security.SecurityRequirement;
import io.swagger.v3.oas.models.security.SecurityScheme;
import io.swagger.v3.oas.models.servers.Server;
import org.springdoc.core.models.GroupedOpenApi;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.context.annotation.Bean;
import org.springframework.context.annotation.Configuration;

import java.util.List;

@Configuration
public class OpenApiConfig {

    @Value("${spring.application.name}")
    private String appName;

    @Value("${server.port:8080}")
    private int port;

    @Value("${server.servlet.context-path:}") // <-- thêm dấu ":" để tránh lỗi khi không có context-path
    private String contextPath;

    @Bean
    public OpenAPI openAPI() {
        String baseUrl = "http://localhost:" + port + contextPath;
        return new OpenAPI()
                .info(new Info()
                        .title("Quản lý rủi ro Restaurant API")
                        .version("v1.0.0")
                        .description("Tài liệu API cho ứng dụng Quản lý rủi ro"))
                .servers(List.of(new Server().url(baseUrl).description("Local Server")))
                .components(new Components().addSecuritySchemes("bearerAuth",
                        new SecurityScheme()
                                .type(SecurityScheme.Type.HTTP)
                                .scheme("bearer")
                                .bearerFormat("JWT")))
                .security(List.of(new SecurityRequirement().addList("bearerAuth")));
    }

    @Bean
    public GroupedOpenApi apiGroup() {
        return GroupedOpenApi.builder()
                .group("quanlyruiro")
                // Đổi lại đúng package controller của bạn
                .packagesToScan("ldh.sinhvien.webqlrr.models.Incidents.Controllers")
                .build();
    }
}
