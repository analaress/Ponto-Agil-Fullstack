package com.playercontabilidade.api_test.domain;

import jakarta.persistence.Column;
import jakarta.persistence.Entity;
import jakarta.persistence.GeneratedValue;
import jakarta.persistence.GenerationType;
import jakarta.persistence.Id;
import jakarta.persistence.Table;
import java.time.OffsetDateTime;

@Entity
@Table(name = "audit_events")
public class AuditEvent {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    @Column(nullable = false, length = 60)
    private String eventType;

    private Long workSessionId;

    private Long collaboratorId;

    @Column(nullable = false, length = 255)
    private String description;

    @Column(nullable = false)
    private OffsetDateTime createdAt = OffsetDateTime.now();

    protected AuditEvent() {
    }

    public AuditEvent(String eventType, Long workSessionId, Long collaboratorId, String description) {
        this.eventType = eventType;
        this.workSessionId = workSessionId;
        this.collaboratorId = collaboratorId;
        this.description = description;
    }

    public Long getId() {
        return id;
    }

    public String getEventType() {
        return eventType;
    }

    public Long getWorkSessionId() {
        return workSessionId;
    }

    public Long getCollaboratorId() {
        return collaboratorId;
    }

    public String getDescription() {
        return description;
    }

    public OffsetDateTime getCreatedAt() {
        return createdAt;
    }
}
