package com.playercontabilidade.api_test.dto;

import jakarta.validation.constraints.NotNull;
import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.Size;
import java.util.List;

public record CheckInRequest(
        @NotNull Long collaboratorId,
        @NotNull @Size(min = 1) List<@NotBlank @Size(max = 255) String> plannedActivities
) {
}
