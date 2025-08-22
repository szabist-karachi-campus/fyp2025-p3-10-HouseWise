import 'package:flutter/material.dart';
import 'package:housewise/admin-components/blue_section_titile.dart';
import 'package:housewise/admin-features/admin-home/presentation/widgets/admin_functions_widget.dart';
import 'package:housewise/admin-components/admin_profile_banner_widget.dart';
import 'package:housewise/admin-features/admin-home/presentation/widgets/notice_board_widget.dart';
import 'package:housewise/config/components/custom_appbar.dart';
import 'package:housewise/config/components/drawer.dart';
import 'package:housewise/config/components/section_title.dart';
import 'package:provider/provider.dart';

import '../../../data/dataProvider/usernameprovider.dart';
import '../../../features/home/presentation/widgets/profile_banner.dart';

class AdminHomeScreen extends StatefulWidget {
  const AdminHomeScreen({super.key});

  @override
  State<AdminHomeScreen> createState() => _AdminHomeScreenState();
}

class _AdminHomeScreenState extends State<AdminHomeScreen> {
  @override
  void initState() {
    super.initState();
    // Load user data on widget init
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<UserProvider>(context, listen: false).loadUser();
    });
  }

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
      appBar: CustomAppBar(title: "Admin Home"),
      drawer: CustomDrawer(),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            ProfileBanner(
              name: userProvider.user?.name ?? 'Unknown User',
              address: 'Admin',
            ),
            // AdminProfileBannerWidget(),
            AdminFunctionsWidget(),
            Divider(height: 20, color: Colors.grey.shade300),
            AdminNoticeBoardWidget()
          ],
        ),
      ),
    );
  }
}
