import 'package:flutter/material.dart';
import 'package:flutter/cupertino.dart';
import 'package:url_launcher/url_launcher.dart';

// Color scheme
const vPrimaryColor = CupertinoColors.activeBlue; // unified primary color
const vSecondaryColor = Color(0xFF95C7E0);
const vWhiteColor = Colors.white;
const vDarkColor = Color(0xff000000);
const vCardBgColor = Color.fromARGB(214, 169, 168, 164);

class ContactTeamScreen extends StatelessWidget {
  const ContactTeamScreen({Key? key}) : super(key: key);

  void _launchDial(String number) async {
    final Uri telUri = Uri(scheme: 'tel', path: number);
    if (await canLaunchUrl(telUri)) {
      await launchUrl(telUri);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          // Solid primary background
          Container(color: vPrimaryColor),
          SafeArea(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Header
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
                  color: vPrimaryColor,
                  child: Column(
                    children: const [
                      Text(
                        'Contact Us',
                        style: TextStyle(
                          fontSize: 32,
                          fontWeight: FontWeight.bold,
                          color: vWhiteColor,
                        ),
                      ),
                      SizedBox(height: 8),
                      Text(
                        'We’re here to help. Reach out anytime!',
                        style: TextStyle(fontSize: 16, color: vWhiteColor),
                        textAlign: TextAlign.center,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),
                // Content cards
                Expanded(
                  child: Container(
                    decoration: const BoxDecoration(
                      color: vWhiteColor,
                      borderRadius: BorderRadius.only(
                        topLeft: Radius.circular(32),
                        topRight: Radius.circular(32),
                      ),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(24.0),
                      child: ListView(
                        children: [
                          _ContactCard(
                            icon: Icons.admin_panel_settings,
                            title: 'Admin: Soban',
                            subtitle: '+92 123 232 32343',
                            detail: 'Hours: Mon - Fri | 24/7',
                            color: vPrimaryColor,
                            onTap: () => _launchDial('+9212323232343'),
                          ),
                          const SizedBox(height: 20),
                          _ContactCard(
                            icon: Icons.support_agent,
                            title: 'Housewise Support',
                            subtitle: 'Umer: 031323455',
                            detail: 'For any app issues',
                            color: vPrimaryColor,
                            onTap: () => _launchDial('031323455'),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ContactCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final String detail;
  final Color color;
  final VoidCallback onTap;

  const _ContactCard({
    Key? key,
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.detail,
    required this.color,
    required this.onTap,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: vCardBgColor,
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: color.withOpacity(0.3),
              blurRadius: 10,
              offset: const Offset(0, 5),
            ),
          ],
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: color,
              ),
              child: Icon(icon, size: 28, color: vWhiteColor),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: vDarkColor,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(subtitle, style: TextStyle(color: color, fontSize: 16)),
                  const SizedBox(height: 4),
                  Text(detail, style: const TextStyle(color: vSecondaryColor)),
                ],
              ),
            ),
            Icon(Icons.arrow_forward_ios, color: color.withOpacity(0.7)),
          ],
        ),
      ),
    );
  }
}
