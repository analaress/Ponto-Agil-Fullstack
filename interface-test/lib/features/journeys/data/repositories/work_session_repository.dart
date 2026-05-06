import 'package:interface_test/core/network/api_client.dart';
import 'package:interface_test/features/journeys/data/models/work_session.dart';

class WorkSessionRepository {
  const WorkSessionRepository(this._api);

  final ApiClient _api;

  Future<List<WorkSession>> list({int? collaboratorId}) async {
    final data = await _api.get<List<dynamic>>(
      '/jornadas',
      query: collaboratorId == null
          ? null
          : {'collaboratorId': collaboratorId.toString()},
    );
    return data
        .map((item) => WorkSession.fromJson(item as Map<String, dynamic>))
        .toList();
  }

  Future<WorkSession> checkIn({
    required int collaboratorId,
    required List<String> plannedActivities,
  }) async {
    final data = await _api.post<Map<String, dynamic>>(
      '/jornadas/check-in',
      body: {
        'collaboratorId': collaboratorId,
        'plannedActivities': plannedActivities,
      },
    );
    return WorkSession.fromJson(data);
  }

  Future<WorkSession> checkOut({
    required int sessionId,
    required List<int> completedPlannedActivityIds,
    required List<String> unplannedActivities,
  }) async {
    final data = await _api.post<Map<String, dynamic>>(
      '/jornadas/$sessionId/check-out',
      body: {
        'completedPlannedActivityIds': completedPlannedActivityIds,
        'unplannedActivities': unplannedActivities,
      },
    );
    return WorkSession.fromJson(data);
  }
}
