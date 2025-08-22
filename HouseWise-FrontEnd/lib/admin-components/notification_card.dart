import 'package:flutter/material.dart';

class NotificationCard extends StatelessWidget {
  final String name;
  final double amount;
  final String status;
  final int day;
  final String dayOfWeek;
  final String dayofMonth;
  final VoidCallback? onSendReminder; // New field

  const NotificationCard({
    super.key,
    required this.name,
    required this.amount,
    required this.status,
    required this.day,
    required this.dayOfWeek,
    required this.dayofMonth,
    this.onSendReminder,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      width: double.infinity,
      height: 80,
      decoration: BoxDecoration(
        color: const Color(0xFFFF5E3A),
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            // Left: name & amount
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  name,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'PKR ${amount.toStringAsFixed(1)}',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                  ),
                ),
              ],
            ),

            // Middle: notification or reminder icon
            Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                onSendReminder != null
                    ? IconButton(
                        icon: const Icon(Icons.notifications_active,
                            color: Colors.white),
                        iconSize: 24,
                        tooltip: 'Send Reminder',
                        onPressed: onSendReminder,
                      )
                    : const Icon(Icons.notifications_none,
                        color: Colors.white70, size: 24),
                const SizedBox(height: 4),
                Text(
                  status,
                  style: const TextStyle(
                    color: Colors.white70,
                    fontSize: 14,
                  ),
                ),
              ],
            ),

            // Right: date info
            Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Row(
                  children: [
                    Container(
                      width: 8,
                      height: 8,
                      decoration: const BoxDecoration(
                        color: Colors.red,
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      day.toString(),
                      style: const TextStyle(
                        color: Colors.black87,
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(width: 8),
                    // Display month here
                    Text(
                      dayofMonth, // Display the month next to the day
                      style: const TextStyle(
                        color: Colors.black87,
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
                Text(
                  dayOfWeek,
                  style: const TextStyle(
                    color: Colors.black87,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
