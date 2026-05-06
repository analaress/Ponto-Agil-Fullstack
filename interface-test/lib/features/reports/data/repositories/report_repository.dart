import 'package:interface_test/core/network/api_client.dart';
import 'package:interface_test/features/reports/data/models/report.dart';

class ReportRepository {
  const ReportRepository(this._api);

  final ApiClient _api;

  Future<Report> consolidated() async {
    final data = await _api.get<Map<String, dynamic>>(
      '/relatorios/consolidado',
    );
    return Report.fromJson(data);
  }
}
