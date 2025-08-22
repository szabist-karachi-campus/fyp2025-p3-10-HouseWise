import '../../../data/network/base_api.dart';
import '../bill_view_model/bill_view_model.dart';
// Your base API import

class BillingRepository {
  final BaseApiServices api;

  BillingRepository({required this.api});

  Future<List<BillingModel>> fetchBillingHistory() async {
    final response = await api.getApi('/water-usage/history');
    // Assuming response is List<dynamic>
    return (response as List).map((e) => BillingModel.fromJson(e)).toList();
  }
}
