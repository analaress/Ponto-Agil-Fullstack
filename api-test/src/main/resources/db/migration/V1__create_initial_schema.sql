CREATE TABLE collaborators (
    id BIGSERIAL PRIMARY KEY,
    name VARCHAR(120) NOT NULL,
    email VARCHAR(160) NOT NULL UNIQUE,
    created_at TIMESTAMP WITH TIME ZONE NOT NULL DEFAULT NOW()
);

CREATE TABLE work_sessions (
    id BIGSERIAL PRIMARY KEY,
    collaborator_id BIGINT NOT NULL REFERENCES collaborators(id),
    status VARCHAR(30) NOT NULL,
    started_at TIMESTAMP WITH TIME ZONE NOT NULL,
    ended_at TIMESTAMP WITH TIME ZONE
);

CREATE INDEX idx_work_sessions_collaborator_status
    ON work_sessions (collaborator_id, status);

CREATE TABLE activities (
    id BIGSERIAL PRIMARY KEY,
    work_session_id BIGINT NOT NULL REFERENCES work_sessions(id),
    description VARCHAR(255) NOT NULL,
    type VARCHAR(30) NOT NULL,
    completed BOOLEAN NOT NULL DEFAULT FALSE
);

CREATE INDEX idx_activities_work_session
    ON activities (work_session_id);
