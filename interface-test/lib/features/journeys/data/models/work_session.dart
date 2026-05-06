import 'package:interface_test/features/collaborators/data/models/collaborator.dart';
import 'package:interface_test/features/journeys/data/models/activity.dart';

class WorkSession {
  const WorkSession({
    required this.id,
    required this.collaborator,
    required this.status,
    required this.startedAt,
    required this.endedAt,
    required this.activities,
  });

  final int id;
  final Collaborator collaborator;
  final String status;
  final DateTime? startedAt;
  final DateTime? endedAt;
  final List<Activity> activities;

  bool get isOpen => status == 'EM_ANDAMENTO';

  List<Activity> get plannedActivities =>
      activities.where((activity) => activity.isPlanned).toList();

  factory WorkSession.fromJson(Map<String, dynamic> json) {
    final activities = json['activities'] as List<dynamic>? ?? [];
    return WorkSession(
      id: json['id'] as int,
      collaborator: Collaborator.fromJson(json['collaborator']),
      status: json['status'] as String,
      startedAt: DateTime.tryParse(json['startedAt'] as String? ?? ''),
      endedAt: DateTime.tryParse(json['endedAt'] as String? ?? ''),
      activities: activities
          .map((item) => Activity.fromJson(item as Map<String, dynamic>))
          .toList(),
    );
  }
}
