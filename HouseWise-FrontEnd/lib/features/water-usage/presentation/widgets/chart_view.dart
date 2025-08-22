import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'package:housewise/config/screen_sizes/screen_sizes.dart';
import 'package:housewise/features/water-usage/presentation/widgets/bar_chart.dart';
import '../../../../data/dataProvider/water_usage.dart';
import '../../repo/usagerepo.dart';

class ChartView extends StatelessWidget {
  const ChartView({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider<YearlyUsageProvider>(
      create: (_) => YearlyUsageProvider(
        repository: Provider.of<YearlyUsageRepository>(context, listen: false),
      )..loadYearlyUsage(),
      child: Consumer<YearlyUsageProvider>(
        builder: (context, provider, _) {
          if (provider.isLoading) {
            return const Center(child: CircularProgressIndicator());
          }
          if (provider.error != null) {
            return Center(child: Text('Error: ${provider.error}'));
          }
          if (provider.yearlyUsage == null) {
            return const Center(child: Text('No data available'));
          }

          final monthVolumes = List<double>.filled(12, 0);

          for (var usage in provider.yearlyUsage!.monthlyUsage) {
            final monthIndex = _monthToIndex(usage.month);
            if (monthIndex != null) {
              monthVolumes[monthIndex] = usage.totalVolume;
            }
          }

          return Container(
            height: ScreenSize(context).screenHeight * 0.3,
            width: ScreenSize(context).screenWidth * 0.9,
            margin: const EdgeInsets.only(top: 10),
            child: MyBarChart(data: monthVolumes),
          );
        },
      ),
    );
  }

  int? _monthToIndex(String month) {
    switch (month.toLowerCase()) {
      case 'january':
      case 'jan':
        return 0;
      case 'february':
      case 'feb':
        return 1;
      case 'march':
      case 'mar':
        return 2;
      case 'april':
      case 'apr':
        return 3;
      case 'may':
        return 4;
      case 'june':
      case 'jun':
        return 5;
      case 'july':
      case 'jul':
        return 6;
      case 'august':
      case 'aug':
        return 7;
      case 'september':
      case 'sep':
        return 8;
      case 'october':
      case 'oct':
        return 9;
      case 'november':
      case 'nov':
        return 10;
      case 'december':
      case 'dec':
        return 11;
      default:
        return null;
    }
  }
}
