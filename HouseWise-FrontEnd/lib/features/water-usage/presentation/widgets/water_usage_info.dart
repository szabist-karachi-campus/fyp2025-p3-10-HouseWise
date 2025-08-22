import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:housewise/config/color/color.dart';
import 'package:housewise/config/components/icons_label_box.dart';
import 'package:housewise/config/components/wave_card.dart';
import '../../../../data/dataProvider/water_usage.dart';
import '../../../../data/dataProvider/userprovider.dart'; // <-- for flow rate

class WaterUsageInformation extends StatelessWidget {
  const WaterUsageInformation({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider<YearlyUsageProvider>(
      create: (_) => YearlyUsageProvider(
        repository: Provider.of(context, listen: false),
      )..loadYearlyUsage(),
      child: Consumer2<YearlyUsageProvider, UserDashboardProvider>(
        builder: (context, yearlyProvider, dashboardProvider, _) {
          if (yearlyProvider.isLoading) {
            return const Center(child: CircularProgressIndicator());
          }

          if (yearlyProvider.error != null) {
            return Center(child: Text("Error: ${yearlyProvider.error}"));
          }

          final double usage = yearlyProvider.yearlyUsage?.totalVolumeYearly ?? 0;
          final double flowRate = dashboardProvider.currentFlowRate;

          return Column(
            children: [
              const IconLabelBox(
                imagePath: "assets/icons/Water Usage Home.png",
                label: "Water usage",
              ),
              Row(
                children: [
                  Expanded(
                    child: WaveCard(
                      title: "Yearly Usage",
                      liters: usage,
                      unit: "L",
                      waveContainerColor: AppColor.vividSkyBlue,
                      waveColor1: AppColor.deepBlue,
                      waveColor2: AppColor.secondary,
                      waveColor3: AppColor.primary,
                      waveColor4: Colors.lightBlue,
                    ),
                  ),
                  Expanded(
                    child: WaveCard(
                      title: "Flow",
                      liters: flowRate,
                      unit: "L/s",
                      waveContainerColor: AppColor.goldenOrange,
                      waveColor1: AppColor.orangeAcccent,
                      waveColor2: AppColor.deepOrange,
                      waveColor3: AppColor.orange,
                      waveColor4: AppColor.amber,
                    ),
                  ),
                ],
              ),
            ],
          );
        },
      ),
    );
  }
}
