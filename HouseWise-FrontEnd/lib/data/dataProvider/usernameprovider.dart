import 'package:housewise/data/network/base_api.dart';
import 'package:flutter/material.dart';


class UserRepository {
  final BaseApiServices api;

  UserRepository({required this.api});

  Future<UserModel> fetchUserProfile() async {
    final response = await api.getApi('/user');
    // The user data is directly the response (not wrapped in data array)
    return UserModel.fromJson(response);
  }
}




class UserProvider extends ChangeNotifier {
  final UserRepository repository;

  UserProvider({required this.repository});

  UserModel? _user;
  bool _isLoading = false;
  String? _error;

  UserModel? get user => _user;
  bool get isLoading => _isLoading;
  String? get error => _error;

  Future<void> loadUser() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _user = await repository.fetchUserProfile();
    } catch (e) {
      _error = e.toString();
    }

    _isLoading = false;
    notifyListeners();
  }
}
class UserModel {
  final int id;
  final String? name;
  final String? email;
  final String? phoneNo;
  final String? flatNo;
  final int? isSuperAdmin;
  final int? isApproved;

  UserModel({
    required this.id,
    this.name,
    this.email,
    this.phoneNo,
    this.flatNo,
    this.isSuperAdmin,
    this.isApproved,
  });

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      id: json['id'],
      name: json['name'] as String?,       // cast nullable string
      email: json['email'] as String?,
      phoneNo: json['phone_no'] as String?,
      flatNo: json['flat_no'] as String?,
      isSuperAdmin: json['is_super_admin'] as int?,
      isApproved: json['is_approved'] as int?,
    );
  }
}
