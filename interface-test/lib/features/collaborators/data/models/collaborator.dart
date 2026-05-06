class Collaborator {
  const Collaborator({
    required this.id,
    required this.name,
    required this.email,
    required this.role,
    required this.createdAt,
  });

  final int id;
  final String name;
  final String email;
  final String role;
  final DateTime? createdAt;

  factory Collaborator.fromJson(Map<String, dynamic> json) {
    return Collaborator(
      id: json['id'] as int,
      name: json['name'] as String,
      email: json['email'] as String,
      role: json['role'] as String? ?? 'COLABORADOR',
      createdAt: DateTime.tryParse(json['createdAt'] as String? ?? ''),
    );
  }
}
