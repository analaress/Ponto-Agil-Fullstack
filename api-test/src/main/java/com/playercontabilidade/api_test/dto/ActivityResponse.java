package com.playercontabilidade.api_test.dto;

import com.playercontabilidade.api_test.domain.Activity;
import com.playercontabilidade.api_test.domain.ActivityType;

public record ActivityResponse(
        Long id,
        String description,
        ActivityType type,
        boolean completed
) {
    public static ActivityResponse from(Activity activity) {
        return new ActivityResponse(
                activity.getId(),
                activity.getDescription(),
                activity.getType(),
                activity.isCompleted()
        );
    }
}
