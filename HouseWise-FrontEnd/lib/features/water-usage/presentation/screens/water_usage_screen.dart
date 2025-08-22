import 'package:flutter/material.dart';
import 'package:provider/provider.dart'; // <-- Add this
import 'package:housewise/config/color/color.dart';

import 'package:housewise/config/components/custom_appbar.dart';
import 'package:housewise/config/screen_sizes/screen_sizes.dart';
import 'package:housewise/config/textstyles/text_styles.dart';

import 'package:housewise/features/home/presentation/widgets/profile_banner.dart';
import 'package:housewise/features/water-usage/presentation/widgets/bar_chart.dart';
import 'package:housewise/features/water-usage/presentation/widgets/chart_view.dart';
import 'package:housewise/features/water-usage/presentation/widgets/water_usage_info.dart';

import '../../../../data/dataProvider/usernameprovider.dart'; // <-- Import UserProvider

class WaterUsageScreen extends StatelessWidget {
  const WaterUsageScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final userProvider = Provider.of<UserProvider>(context);

    if (userProvider.isLoading) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    if (userProvider.error != null) {
      return Scaffold(
        body: Center(child: Text("Error: ${userProvider.error}")),
      );
    }

    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: CustomAppBar(
        title: "Water Usage",
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(vertical: 20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ProfileBanner(
              name: userProvider.user?.name ?? "Unknown User",
              address: "Flat no : ${userProvider.user?.flatNo ?? "-"}",
            ),
            const SizedBox(height: 16),
            const WaterUsageInformation(),
            const SizedBox(height: 16),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Text(
                "Yearly Usage History",
                style: AppTextStyles.largeBold.copyWith(
                  fontSize: 18,
                  color: AppColor.black.withAlpha(150),
                ),
              ),
            ),
            const SizedBox(height: 8),
            const ChartView(),
          ],
        ),
      ),
    );
  }
}
