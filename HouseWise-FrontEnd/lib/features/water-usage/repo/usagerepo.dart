import '../../../data/network/base_api.dart';
import '../model/yearlyusagemodel.dart';

class YearlyUsageRepository {
  final BaseApiServices api;

  YearlyUsageRepository({required this.api});

  Future<YearlyUsageSummary> fetchYearlyUsageSummary() async {
    final response = await api.getApi('/getYearlyUsageSummary');
    return YearlyUsageSummary.fromJson(response as Map<String, dynamic>);
  }
}
