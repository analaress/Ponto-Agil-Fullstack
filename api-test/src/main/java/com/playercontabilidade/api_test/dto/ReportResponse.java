package com.playercontabilidade.api_test.dto;

import java.math.BigDecimal;

public record ReportResponse(
        BigDecimal totalWorkedHours,
        long plannedActivities,
        long completedActivities,
        long unplannedActivities,
        BigDecimal adherencePercentage
) {
}
