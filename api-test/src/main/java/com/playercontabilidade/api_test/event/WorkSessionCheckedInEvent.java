package com.playercontabilidade.api_test.event;

public record WorkSessionCheckedInEvent(
        Long workSessionId,
        Long collaboratorId,
        int plannedActivities
) {
}
