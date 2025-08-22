class Defaulter {
  final int id;
  final int userId;
  final double payableAmount;
  final double? paidAmount;
  final DateTime usageDate;
  final bool isPaid;
  final User user;

  Defaulter({
    required this.id,
    required this.userId,
    required this.payableAmount,
    this.paidAmount,
    required this.usageDate,
    required this.isPaid,
    required this.user,
  });

  factory Defaulter.fromJson(Map<String, dynamic> json) {
    return Defaulter(
      id: json['id'],
      userId: json['user_id'],
      payableAmount: double.parse(json['payable_amount'] ?? '0'),
      paidAmount: json['paid_amount'] != null
          ? double.tryParse(json['paid_amount'].toString())
          : null,
      usageDate: DateTime.parse(json['usage_date']),
      isPaid: json['is_paid'] == 1 || json['is_paid'] == true,
      user: User.fromJson(json['user']),
    );
  }
}

class User {
  final int id;
  final String name;
  final String flatNo;

  User({
    required this.id,
    required this.name,
    required this.flatNo,
  });

  factory User.fromJson(Map<String, dynamic> json) {
    return User(
      id: json['id'],
      name: json['name'],
      flatNo: json['flat_no'],
    );
  }
}
