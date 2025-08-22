import 'package:flutter/material.dart';
import '../../admin-features/defaulters/deaulters model/defaulter_model.dart';
import '../../admin-features/defaulters/repository/defaulter_repository.dart';


class DefaultersProvider extends ChangeNotifier {
  final DefaultersRepository repository;

  List<Defaulter> _defaulters = [];
  bool _isLoading = false;
  String? _errorMessage;

  DefaultersProvider({required this.repository});

  List<Defaulter> get defaulters => _defaulters;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  Future<void> fetchDefaulters() async {
    try {
      _isLoading = true;
      _errorMessage = null;
      notifyListeners();

      _defaulters = await repository.fetchDefaulters();
    } catch (e) {
      _errorMessage = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Returns only unpaid defaulters with payable amount > 0
  List<Defaulter> getFilteredDefaulters() {
    return _defaulters.where((defaulter) {
      return !defaulter.isPaid && defaulter.payableAmount > 0;
    }).toList();
  }
}
