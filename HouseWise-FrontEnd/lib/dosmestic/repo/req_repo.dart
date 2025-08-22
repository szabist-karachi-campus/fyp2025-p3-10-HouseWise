import 'package:housewise/data/network/base_api.dart';
import '../model/domesticreq_model.dart';


class MaintenanceReportRepository {
  final BaseApiServices api;

  MaintenanceReportRepository({required this.api});

  Future<List<MaintenanceReport>> fetchReports() async {
    final response = await api.getApi('/maintenance/maintenance-request');
    return (response['data'] as List)
        .map((e) => MaintenanceReport.fromJson(e))
        .toList();
  }
}
