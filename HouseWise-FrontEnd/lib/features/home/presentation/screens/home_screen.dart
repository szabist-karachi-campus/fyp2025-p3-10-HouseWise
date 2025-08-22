import 'package:flutter/material.dart';
import 'package:provider/provider.dart'; // <-- Import provider
import 'package:housewise/config/components/custom_appbar.dart';
import 'package:housewise/config/components/drawer.dart';
import 'package:housewise/config/components/section_title.dart';
import 'package:housewise/features/home/presentation/widgets/carousel_view_widget.dart';
import 'package:housewise/features/home/presentation/widgets/functions_widget.dart';
import 'package:housewise/features/home/presentation/widgets/notice_board_widget.dart';
import 'package:housewise/features/home/presentation/widgets/payment_info_widget.dart';
import 'package:housewise/features/home/presentation/widgets/profile_banner.dart';
import 'package:housewise/features/home/presentation/widgets/water_info_widget.dart';

import '../../../../data/dataProvider/usernameprovider.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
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

    // Print user info to console for debugging
    // print('User data in HomeScreen: ${userProvider.user?.toJson()}');

    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: CustomAppBar(title: "Home"),
      drawer: const CustomDrawer(),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ProfileBanner(
              name: userProvider.user?.name ?? 'Unknown User',
              address: 'Flat no: ${userProvider.user?.flatNo ?? '-'}',
            ),
            const WaterInfo(),
            const PaymentInfo(),
            const CarouselViewImages(),
            const SectionTitleBox(title: "Functions"),
            const Functions(),
            const SectionTitleBox(title: "Notice Board"),
            const NoticeBoard(),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }
}
