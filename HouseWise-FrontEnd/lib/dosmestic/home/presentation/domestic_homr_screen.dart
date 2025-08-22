import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'package:housewise/config/components/custom_appbar.dart';
import 'package:housewise/config/components/section_title.dart';
import 'package:housewise/dosmestic/home/presentation/widgets/request_list_widget.dart';
import 'package:housewise/features/home/presentation/widgets/profile_banner.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../data/dataProvider/usernameprovider.dart';

class DomesticHomeScreen extends StatefulWidget {
  const DomesticHomeScreen({super.key});

  @override
  State<DomesticHomeScreen> createState() => _DomesticHomeScreenState();
}

class _DomesticHomeScreenState extends State<DomesticHomeScreen> {
  @override
  void initState() {
    super.initState();
    // Trigger loading user data
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<UserProvider>(context, listen: false).loadUser();
    });
  }

  @override
  Widget build(BuildContext context) {
    final userProvider = Provider.of<UserProvider>(context);

    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: CustomAppBar(
        applyLeading: false,
        title: "Domestic Home",
        isDommestic: true,
        onLogout: () {
          print("Logout tapped");
          // Navigate to login screen after logout
          Navigator.of(context, rootNavigator: true).pushNamedAndRemoveUntil("/login",(route) => false,);
        },
      ),
      body: userProvider.isLoading
          ? const Center(child: CircularProgressIndicator())
          : userProvider.error != null
          ? Center(child: Text("Error: ${userProvider.error}"))
          : userProvider.user == null
          ? const Center(child: Text("No user data found"))
          : Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ProfileBanner(
            name: userProvider.user!.name ?? '',     // use ?? fallback here
            address: userProvider.user!.email ?? '', // use ?? fallback here
          ),

          const SectionTitleBox(title: "Requests"),
          const Expanded(child: DomesticComplainsList()),
        ],
      ),
    );
  }
}
