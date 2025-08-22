import 'package:flutter/material.dart';
import 'package:provider/provider.dart'; // Import provider
import 'package:shared_preferences/shared_preferences.dart';

import 'package:housewise/config/color/color.dart';
import 'package:housewise/config/components/custom_drawer_title.dart';
import 'package:housewise/config/textstyles/text_styles.dart';
import 'package:housewise/features/auth/login/login_screen.dart';
import '../routes/routes_name.dart';

import '../../../data/dataProvider/usernameprovider.dart'; // Import your UserProvider

class CustomDrawer extends StatelessWidget {
  const CustomDrawer({super.key});

  @override
  Widget build(BuildContext context) {
    final userProvider = Provider.of<UserProvider>(context);
    final user = userProvider.user;

    // Debug print
    // print("User data in drawer: ${user?.toJson()}");

    final userName = user?.name ?? 'User';

    return Drawer(
      child: Container(
        color: AppColor.primary,
        child: Column(
          children: [
            DrawerHeader(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [AppColor.primary, AppColor.secondary],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  CircleAvatar(
                    backgroundColor: AppColor.white,
                    radius: 32,
                    child: Icon(
                      Icons.person,
                      size: 36,
                      color: AppColor.primary,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    'Hello, $userName!',
                    style: AppTextStyles.largeBold.copyWith(color: AppColor.white),
                  ),
                ],
              ),
            ),
            CustomDrawerTile(
              icon: Icons.home_outlined,
              title: 'Home',
              onTap: () {
                Navigator.pop(context);
                // Add navigation logic if needed
              },
            ),
            const Expanded(child: SizedBox()),
            const Divider(color: Colors.white54, height: 1),
            CustomDrawerTile(
              icon: Icons.logout_outlined,
              title: 'Logout',
              onTap: () async {
                print("Logout tapped");
                final prefs = await SharedPreferences.getInstance();
                await prefs.clear();

                // Navigate to login screen after logout
                Navigator.of(context, rootNavigator: true).pushNamed("/login");
              },
            ),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }
}
