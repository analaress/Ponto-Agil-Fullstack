import 'package:interface_test/core/network/api_client.dart';
import 'package:interface_test/features/collaborators/data/models/collaborator.dart';

class CollaboratorRepository {
  const CollaboratorRepository(this._api);

  final ApiClient _api;

  Future<List<Collaborator>> list() async {
    final data = await _api.get<List<dynamic>>('/colaboradores');
    return data
        .map((item) => Collaborator.fromJson(item as Map<String, dynamic>))
        .toList();
  }

  Future<Collaborator> create({
    required String name,
    required String email,
    required String role,
  }) async {
    final data = await _api.post<Map<String, dynamic>>(
      '/colaboradores',
      body: {'name': name, 'email': email, 'role': role},
    );
    return Collaborator.fromJson(data);
  }
}
