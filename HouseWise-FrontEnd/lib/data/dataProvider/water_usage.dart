import 'package:flutter/material.dart';
import '../../features/water-usage/model/yearlyusagemodel.dart';
import '../../features/water-usage/repo/usagerepo.dart';

class YearlyUsageProvider extends ChangeNotifier {
  final YearlyUsageRepository repository;

  YearlyUsageProvider({required this.repository});

  YearlyUsageSummary? _yearlyUsage;
  bool _isLoading = false;
  String? _error;

  YearlyUsageSummary? get yearlyUsage => _yearlyUsage;
  bool get isLoading => _isLoading;
  String? get error => _error;

  Future<void> loadYearlyUsage() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final data = await repository.fetchYearlyUsageSummary();
      _yearlyUsage = data;
    } catch (e) {
      _error = e.toString();
    }

    _isLoading = false;
    notifyListeners();
  }
}
