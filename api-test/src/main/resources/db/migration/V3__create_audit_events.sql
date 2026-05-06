CREATE TABLE audit_events (
    id BIGSERIAL PRIMARY KEY,
    event_type VARCHAR(60) NOT NULL,
    work_session_id BIGINT REFERENCES work_sessions(id),
    collaborator_id BIGINT REFERENCES collaborators(id),
    description VARCHAR(255) NOT NULL,
    created_at TIMESTAMP WITH TIME ZONE NOT NULL DEFAULT NOW()
);

CREATE INDEX idx_audit_events_work_session
    ON audit_events (work_session_id);

CREATE INDEX idx_audit_events_collaborator
    ON audit_events (collaborator_id);
