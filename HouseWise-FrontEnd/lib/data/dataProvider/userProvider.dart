import 'dart:async';
import 'package:flutter/material.dart';
import 'package:housewise/features/home/repository/home_repository.dart';
import 'package:housewise/admin-features/admin-home/presentation/widgets/admin_notice_board_widget.dart';

class UserDashboardProvider extends ChangeNotifier {
  final UserDashboardRepository repository;

  UserDashboardProvider({required this.repository}) {
    _startAutoRefresh();
  }

  double waterUsage = 0.0;
  double currentFlowRate = 0.0;
  double payableAmount = 0.0;
  bool isPaid = false;
  List<Notice> notices = [];
  bool isLoading = false;

  Timer? _refreshTimer;

  Future<void> fetchWaterUsageData() async {
    try {
      isLoading = true;
      notifyListeners();

      final data = await repository.fetchWaterUsage();
      waterUsage = data['monthly_usage'] ?? 0.0;
      currentFlowRate = double.tryParse(data['current_flow_rate'].toString()) ?? 0.0;
      payableAmount = data['payable_amount'] ?? 0.0;
      isPaid = data['is_paid'] == 1;
    } catch (e) {
      print('Error fetching water usage: $e');
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  Future<void> fetchNotices() async {
    try {
      isLoading = true;
      notifyListeners();

      notices = await repository.fetchNotices();
    } catch (e) {
      print('Error fetching notices: $e');
      notices = [];
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  void _startAutoRefresh() {
    // Update every 5 seconds, adjust duration as needed
    _refreshTimer = Timer.periodic(const Duration(seconds: 5), (_) {
      fetchWaterUsageData();
    });
  }

  @override
  void dispose() {
    _refreshTimer?.cancel();
    super.dispose();
  }
}
