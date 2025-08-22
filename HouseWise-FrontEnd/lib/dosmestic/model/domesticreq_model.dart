class MaintenanceReport {
  final int id;
  final int userId;
  final String details;
  final String? remarks;
  final String? photoPath;
  final bool isClosed;
  final DateTime createdAt;
  final User user;

  MaintenanceReport({
    required this.id,
    required this.userId,
    required this.details,
    this.remarks,
    this.photoPath,
    required this.isClosed,
    required this.createdAt,
    required this.user,
  });

  factory MaintenanceReport.fromJson(Map<String, dynamic> json) {
    return MaintenanceReport(
      id: json['id'],
      userId: json['user_id'],
      details: json['details'],
      remarks: json['remarks'],
      photoPath: json['photo_path'],
      isClosed: json['is_closed'],
      createdAt: DateTime.parse(json['created_at']),
      user: User.fromJson(json['user']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'user_id': userId,
      'details': details,
      'remarks': remarks,
      'photo_path': photoPath,
      'is_closed': isClosed,
      'created_at': createdAt.toIso8601String(),
      'user': user.toJson(),
    };
  }
}

class User {
  final int id;
  final String name;
  final String phoneNo;
  final String flatNo;

  User({
    required this.id,
    required this.name,
    required this.phoneNo,
    required this.flatNo,
  });

  factory User.fromJson(Map<String, dynamic> json) {
    return User(
      id: json['id'],
      name: json['name'],
      phoneNo: json['phone_no'],
      flatNo: json['flat_no'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'phone_no': phoneNo,
      'flat_no': flatNo,
    };
  }
}
