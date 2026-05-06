class Activity {
  const Activity({
    required this.id,
    required this.description,
    required this.type,
    required this.completed,
  });

  final int id;
  final String description;
  final String type;
  final bool completed;

  bool get isPlanned => type == 'PLANEJADA';

  factory Activity.fromJson(Map<String, dynamic> json) {
    return Activity(
      id: json['id'] as int,
      description: json['description'] as String,
      type: json['type'] as String,
      completed: json['completed'] as bool,
    );
  }
}
