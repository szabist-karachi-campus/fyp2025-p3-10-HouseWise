import 'package:flutter/material.dart';
import 'package:housewise/config/color/color.dart';
import 'package:housewise/config/components/status_info_card.dart';
import 'package:provider/provider.dart';
import '../../../../data/dataProvider/userprovider.dart';

class PaymentInfo extends StatelessWidget {
  const PaymentInfo({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<UserDashboardProvider>(context);

    final double waterUsage = provider.waterUsage;
    double payableAmount = 0;

    // Billing logic
    if (waterUsage <= 10000) {
      payableAmount = waterUsage * 5;
    } else if (waterUsage <= 20000) {
      payableAmount = waterUsage * 10;
    } else {
      payableAmount = waterUsage * 15;
    }

    // Scale text based on device width (base width = 400)
    final scale = MediaQuery.of(context).size.width / 400;

    return MediaQuery(
      data: MediaQuery.of(context).copyWith(textScaleFactor: scale),
      child: Padding(
        padding: const EdgeInsets.all(5),
        child: Row(
          children: [
            Expanded(
              child: StatusInfoCard(
                title: provider.isPaid ? "Paid" : "Unpaid",
                subtitle: "Bill",
                backgroundColor:
                    provider.isPaid ? AppColor.freshGreen : AppColor.vividRed,
              ),
            ),
            Expanded(
              child: StatusInfoCard(
                title: payableAmount.toStringAsFixed(2),
                subtitle: "Amount",
                backgroundColor: AppColor.vividRed,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
