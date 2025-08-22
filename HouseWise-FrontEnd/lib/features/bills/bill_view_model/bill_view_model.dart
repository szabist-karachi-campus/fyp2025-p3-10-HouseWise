class BillingModel {
  final int id;
  final int userId;
  final double flowRate;
  final String volume;
  final double payableAmount;
  final String paidAmount;
  final String paidDate;
  final int isPaid;
  final String usageDate;

  BillingModel({
    required this.id,
    required this.userId,
    required this.flowRate,
    required this.volume,
    required this.payableAmount,
    required this.paidAmount,
    required this.paidDate,
    required this.isPaid,
    required this.usageDate,
  });

  factory BillingModel.fromJson(Map<String, dynamic> json) {
    return BillingModel(
      id: json['id'],
      userId: json['user_id'],
      flowRate: double.tryParse(json['flow_rate'].toString()) ?? 0.0,
      volume: json['volume'],
      payableAmount: double.tryParse(json['payable_amount'].toString()) ?? 0.0,
      paidAmount: json['paid_amount'].toString(),
      paidDate: json['paid_date'] ?? '',
      isPaid: json['is_paid'],
      usageDate: json['usage_date'],
    );
  }
}
