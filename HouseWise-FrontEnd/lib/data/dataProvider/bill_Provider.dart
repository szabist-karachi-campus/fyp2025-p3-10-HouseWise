import 'package:flutter/foundation.dart';
import '../../features/bills/bill_view_model/bill_view_model.dart';
import '../../features/bills/repository/bill_repo.dart';


class BillingProvider with ChangeNotifier {
  final BillingRepository repository;

  BillingProvider({required this.repository});

  List<BillingModel> _history = [];
  bool _isLoading = false;
  String? _error;

  List<BillingModel> get history => _history;
  bool get isLoading => _isLoading;
  String? get error => _error;

  Future<void> fetchBillingHistory() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _history = await repository.fetchBillingHistory();
    } catch (e) {
      _error = e.toString();
      _history = [];
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
}
