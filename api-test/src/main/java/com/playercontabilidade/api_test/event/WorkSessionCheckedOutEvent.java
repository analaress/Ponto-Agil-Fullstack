package com.playercontabilidade.api_test.event;

public record WorkSessionCheckedOutEvent(
        Long workSessionId,
        Long collaboratorId,
        int completedPlannedActivities,
        int unplannedActivities
) {
}
