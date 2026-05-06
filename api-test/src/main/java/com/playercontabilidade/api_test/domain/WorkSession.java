package com.playercontabilidade.api_test.domain;

import jakarta.persistence.CascadeType;
import jakarta.persistence.Column;
import jakarta.persistence.Entity;
import jakarta.persistence.EnumType;
import jakarta.persistence.Enumerated;
import jakarta.persistence.FetchType;
import jakarta.persistence.GeneratedValue;
import jakarta.persistence.GenerationType;
import jakarta.persistence.Id;
import jakarta.persistence.JoinColumn;
import jakarta.persistence.ManyToOne;
import jakarta.persistence.OneToMany;
import jakarta.persistence.Table;
import java.time.OffsetDateTime;
import java.util.ArrayList;
import java.util.Collections;
import java.util.List;

@Entity
@Table(name = "work_sessions")
public class WorkSession {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    @ManyToOne(fetch = FetchType.LAZY, optional = false)
    @JoinColumn(name = "collaborator_id", nullable = false)
    private Collaborator collaborator;

    @Enumerated(EnumType.STRING)
    @Column(nullable = false, length = 30)
    private WorkSessionStatus status = WorkSessionStatus.EM_ANDAMENTO;

    @Column(nullable = false)
    private OffsetDateTime startedAt = OffsetDateTime.now();

    private OffsetDateTime endedAt;

    @OneToMany(mappedBy = "workSession", cascade = CascadeType.ALL, orphanRemoval = true)
    private List<Activity> activities = new ArrayList<>();

    protected WorkSession() {
    }

    public WorkSession(Collaborator collaborator) {
        this.collaborator = collaborator;
    }

    public Long getId() {
        return id;
    }

    public Collaborator getCollaborator() {
        return collaborator;
    }

    public WorkSessionStatus getStatus() {
        return status;
    }

    public OffsetDateTime getStartedAt() {
        return startedAt;
    }

    public OffsetDateTime getEndedAt() {
        return endedAt;
    }

    public List<Activity> getActivities() {
        return Collections.unmodifiableList(activities);
    }

    public void addPlannedActivity(String description) {
        activities.add(new Activity(this, description, ActivityType.PLANEJADA, false));
    }

    public void addUnplannedActivity(String description) {
        activities.add(new Activity(this, description, ActivityType.NAO_PLANEJADA, true));
    }

    public void close(OffsetDateTime endedAt) {
        this.status = WorkSessionStatus.ENCERRADA;
        this.endedAt = endedAt;
    }

    public boolean isOpen() {
        return status == WorkSessionStatus.EM_ANDAMENTO;
    }
}
