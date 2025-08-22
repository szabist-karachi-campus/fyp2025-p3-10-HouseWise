// user_dashboard_repository.dart
import 'package:housewise/data/network/base_api.dart';

import '../../../admin-features/admin-home/presentation/widgets/admin_notice_board_widget.dart';
import '../home_view_model/home_view_model.dart';

class UserDashboardRepository {
  final BaseApiServices api;

  UserDashboardRepository({required this.api});

  Future<List<Notice>> fetchNotices() async {
    final response = await api.getApi('/notice-board');
    return (response as List).map((e) => Notice.fromJson(e)).toList();
  }

  Future<Map<String, dynamic>> fetchWaterUsage() async {
    final response = await api.getApi('/water-usage');
    return response;
  }
}


