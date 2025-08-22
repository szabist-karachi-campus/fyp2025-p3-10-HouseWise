import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:housewise/config/color/color.dart';
import 'package:housewise/config/screen_sizes/screen_sizes.dart';
import 'package:housewise/config/textstyles/text_styles.dart';
import '../../../data/dataProvider/usernameprovider.dart';

class AdminProfileBannerWidget extends StatelessWidget {
  const AdminProfileBannerWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<UserProvider>(
      builder: (context, userProvider, child) {
        // More robust null checks
        final userName = userProvider.user?.name ?? 'Loading...';
        final userRole =
            (userProvider.user?.isSuperAdmin == 1) ? 'Admin' : 'User';

        return Stack(
          children: [
            SizedBox(
              height: MediaQuery.of(context).size.height * 0.25,
              width: double.infinity,
              child: Image.asset(
                "assets/icons/WhatsApp Image 2025-04-28 at 8.12.33 PM.jpeg",
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) => Container(
                  color: Colors.grey[300],
                  child: const Icon(Icons.error),
                ),
              ),
            ),
            Positioned.fill(
              child: Opacity(
                opacity: 0.95,
                child: Container(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [AppColor.primary, AppColor.secondary],
                    ),
                  ),
                ),
              ),
            ),
            Positioned(
              left: ScreenSize(context).screenWidth * 0.30,
              top: ScreenSize(context).screenHeight * 0.13,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    userProvider.user?.name.toString() ?? "",
                    style: AppTextStyles.mediumSemiBold
                        .copyWith(color: AppColor.white),
                  ),
                  const SizedBox(height: 5),
                  Row(
                    children: [
                      Text(
                        'Admin',
                        style: AppTextStyles.mediumRegular
                            .copyWith(color: AppColor.white),
                      ),
                      const SizedBox(width: 5),
                      Container(
                        height: 20,
                        width: 20,
                        decoration: BoxDecoration(
                            shape: BoxShape.circle, color: AppColor.primary),
                        child: Icon(
                          Icons.arrow_forward_ios_rounded,
                          size: 18,
                          color: AppColor.white,
                        ),
                      )
                    ],
                  )
                ],
              ),
            )
          ],
        );
      },
    );
  }
}
