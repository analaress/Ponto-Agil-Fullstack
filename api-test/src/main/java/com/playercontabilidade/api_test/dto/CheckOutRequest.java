package com.playercontabilidade.api_test.dto;

import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.NotNull;
import jakarta.validation.constraints.Size;
import java.util.List;

public record CheckOutRequest(
        @NotNull List<Long> completedPlannedActivityIds,
        @NotNull List<@NotBlank @Size(max = 255) String> unplannedActivities
) {
}
