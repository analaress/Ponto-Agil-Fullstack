import 'package:interface_test/features/journeys/data/models/work_session.dart';

class Report {
  const Report({
    required this.totalWorkedHours,
    required this.plannedActivities,
    required this.completedActivities,
    required this.unplannedActivities,
    required this.adherencePercentage,
  });

  final double totalWorkedHours;
  final int plannedActivities;
  final int completedActivities;
  final int unplannedActivities;
  final double adherencePercentage;

  int get completedPlannedActivities =>
      (completedActivities - unplannedActivities).clamp(0, completedActivities);

  factory Report.fromSessions(
    List<WorkSession> sessions, {
    bool includePlanned = true,
    bool includeUnplanned = true,
  }) {
    var totalMinutes = 0;
    var plannedActivities = 0;
    var completedPlannedActivities = 0;
    var unplannedActivities = 0;

    for (final session in sessions.where((session) => !session.isOpen)) {
      final startedAt = session.startedAt;
      final endedAt = session.endedAt;
      if (startedAt != null && endedAt != null && endedAt.isAfter(startedAt)) {
        totalMinutes += endedAt.difference(startedAt).inMinutes;
      }

      if (includePlanned) {
        final planned = session.activities.where((activity) {
          return activity.isPlanned;
        }).toList();
        plannedActivities += planned.length;
        completedPlannedActivities += planned.where((activity) {
          return activity.completed;
        }).length;
      }

      if (includeUnplanned) {
        unplannedActivities += session.activities.where((activity) {
          return !activity.isPlanned;
        }).length;
      }
    }

    final completedActivities =
        completedPlannedActivities + unplannedActivities;
    return Report(
      totalWorkedHours: totalMinutes / 60,
      plannedActivities: plannedActivities,
      completedActivities: completedActivities,
      unplannedActivities: unplannedActivities,
      adherencePercentage: plannedActivities == 0
          ? 0
          : completedPlannedActivities / plannedActivities * 100,
    );
  }

  factory Report.fromJson(Map<String, dynamic> json) {
    return Report(
      totalWorkedHours: _asDouble(json['totalWorkedHours']),
      plannedActivities: json['plannedActivities'] as int? ?? 0,
      completedActivities: json['completedActivities'] as int? ?? 0,
      unplannedActivities: json['unplannedActivities'] as int? ?? 0,
      adherencePercentage: _asDouble(json['adherencePercentage']),
    );
  }

  static double _asDouble(Object? value) {
    if (value is num) return value.toDouble();
    if (value is String) return double.tryParse(value) ?? 0;
    return 0;
  }
}
