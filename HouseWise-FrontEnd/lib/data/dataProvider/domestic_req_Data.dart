import 'package:flutter/material.dart';
import '../../dosmestic/model/domesticreq_model.dart';
import '../../dosmestic/repo/req_repo.dart';

class MaintenanceReportProvider extends ChangeNotifier {
  final MaintenanceReportRepository repository;

  MaintenanceReportProvider({required this.repository});

  List<MaintenanceReport> _reports = [];
  bool _isLoading = false;

  List<MaintenanceReport> get reports => _reports;
  bool get isLoading => _isLoading;

  Future<void> fetchReports() async {
    try {
      _isLoading = true;
      notifyListeners();

      _reports = await repository.fetchReports();
    } catch (e) {
      print("Error fetching maintenance reports: $e");
      _reports = [];
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

}
