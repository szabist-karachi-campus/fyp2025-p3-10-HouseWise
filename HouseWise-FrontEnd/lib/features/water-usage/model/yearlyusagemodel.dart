import 'package:housewise/data/network/base_api.dart';

class MonthlyUsage {
  final String month;
  final double totalVolume;

  MonthlyUsage({
    required this.month,
    required this.totalVolume,
  });

  factory MonthlyUsage.fromJson(Map<String, dynamic> json) {
    return MonthlyUsage(
      month: json['month'] as String,
      totalVolume: (json['total_volume'] as num).toDouble(),
    );
  }
}

class YearlyUsageSummary {
  final int userId;
  final String year;
  final double totalVolumeYearly;
  final List<MonthlyUsage> monthlyUsage;

  YearlyUsageSummary({
    required this.userId,
    required this.year,
    required this.totalVolumeYearly,
    required this.monthlyUsage,
  });

  factory YearlyUsageSummary.fromJson(Map<String, dynamic> json) {
    var monthlyList = (json['monthly_usage'] as List<dynamic>)
        .map((e) => MonthlyUsage.fromJson(e as Map<String, dynamic>))
        .toList();

    return YearlyUsageSummary(
      userId: json['user_id'] as int,
      year: json['year'] as String,
      totalVolumeYearly: (json['total_volume_yearly'] as num).toDouble(),
      monthlyUsage: monthlyList,
    );
  }
}


