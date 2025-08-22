import 'package:flutter/material.dart';
import 'package:housewise/config/color/color.dart';
import 'package:housewise/config/components/custom_appbar.dart';
import 'package:housewise/config/components/drawer.dart';
import 'package:housewise/features/bills/presentation/widgets/billing_and_payment_history_widget.dart';
import 'package:housewise/features/home/presentation/widgets/profile_banner.dart';
import 'package:housewise/features/paynow/presentation/widgets/amount_due_widget.dart';
import 'package:provider/provider.dart';
import '../../../../data/dataProvider/usernameprovider.dart';

class BillsScreen extends StatelessWidget {
  BillsScreen({super.key}); // Remove const to allow using billingKey

  final GlobalKey<BillingAndPaymentHistoryState> billingKey = GlobalKey();

  @override
  Widget build(BuildContext context) {
    final userProvider = Provider.of<UserProvider>(context);

    return Scaffold(
      backgroundColor: AppColor.lightGray,
      extendBodyBehindAppBar: true,
      appBar: const CustomAppBar(title: "Bills"),
      drawer: const CustomDrawer(),

      // 🟦 Body with button manually positioned
      body: Stack(
        children: [
          SingleChildScrollView(
            padding: const EdgeInsets.only(bottom: 80),
            child: Column(
              children: [
                ProfileBanner(
                  name: userProvider.user?.name,
                  address: userProvider.user?.flatNo,
                ),
                AmountDue(),
                BillingAndPaymentHistory(key: billingKey),
              ],
            ),
          ),
          Positioned(
            bottom: 20,
            left: 20, // ⬅️ Left aligned
            child: FloatingActionButton(
              backgroundColor: AppColor.black,
              onPressed: () {
                billingKey.currentState?.generatePdf(context);
              },
              tooltip: "Export PDF",
              child: const Icon(Icons.picture_as_pdf, color: Colors.white),
            ),
          ),
        ],
      ),
    );
  }
}
