package ldh.sinhvien.webqlrr.models.Incidents.Entities;

import com.fasterxml.jackson.databind.JsonNode;
import io.hypersistence.utils.hibernate.type.json.JsonType;
import jakarta.persistence.*;
import lombok.Getter;
import lombok.Setter;
import org.hibernate.annotations.Type;

import java.time.Instant;

@Entity
@Table(name = "notifications")
@Getter
@Setter
public class Notification {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    private Long userId;
    private Long refIncidentId;
    private String type;
    private String channel;

    @Type(JsonType.class)
    @Column(columnDefinition = "jsonb")
    private JsonNode payload;

    private boolean read;
    private Instant readAt;
    private Instant createdAt;
}
