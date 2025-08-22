import 'package:housewise/data/network/base_api.dart';

import '../../../dosmestic/model/domesticreq_model.dart';

class CompReportRepository {
  final BaseApiServices api;

  CompReportRepository({required this.api});

  Future<List<MaintenanceReport>> fetchReports() async {
    final response = await api.getApi('/maintenance-request');
    return (response['data'] as List)
        .map((e) => MaintenanceReport.fromJson(e))
        .toList();
  }
}
