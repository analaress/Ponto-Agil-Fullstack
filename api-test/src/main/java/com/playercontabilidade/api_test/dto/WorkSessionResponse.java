package com.playercontabilidade.api_test.dto;

import com.playercontabilidade.api_test.domain.WorkSession;
import com.playercontabilidade.api_test.domain.WorkSessionStatus;
import java.time.OffsetDateTime;
import java.util.List;

public record WorkSessionResponse(
        Long id,
        CollaboratorResponse collaborator,
        WorkSessionStatus status,
        OffsetDateTime startedAt,
        OffsetDateTime endedAt,
        List<ActivityResponse> activities
) {
    public static WorkSessionResponse from(WorkSession workSession) {
        return new WorkSessionResponse(
                workSession.getId(),
                CollaboratorResponse.from(workSession.getCollaborator()),
                workSession.getStatus(),
                workSession.getStartedAt(),
                workSession.getEndedAt(),
                workSession.getActivities().stream().map(ActivityResponse::from).toList()
        );
    }
}
