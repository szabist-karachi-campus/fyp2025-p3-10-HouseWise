import 'package:flutter/material.dart';
import 'package:housewise/admin-components/notification_card.dart';
import 'package:provider/provider.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../../data/dataProvider/defaulter_provider.dart';
import '../../deaulters model/defaulter_model.dart';
import '../../../../services/baseurl.dart';

class DefaultersListWidget extends StatelessWidget {
  const DefaultersListWidget({super.key});

  Future<void> _sendReminder(BuildContext context, int userId) async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('Token');

    final url = Uri.parse('$baseUrl/water-usage/$userId/send-reminder');

    try {
      final response = await http.post(
        url,
        headers: {
          'Authorization': 'Bearer $token',
          'Accept': 'application/json',
        },
      );

      if (response.statusCode == 200) {
        final json = jsonDecode(response.body);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(json['message'] ?? 'Reminder sent')),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to send reminder')),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error: $e')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final defaultersProvider = Provider.of<DefaultersProvider>(context);

    if (defaultersProvider.isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (defaultersProvider.errorMessage != null) {
      return Center(child: Text('Error: ${defaultersProvider.errorMessage}'));
    }

    final List<Defaulter> defaulters =
        defaultersProvider.getFilteredDefaulters();

    if (defaulters.isEmpty) {
      return const Center(child: Text('No defaulters found.'));
    }

    return ListView.builder(
      padding: const EdgeInsets.only(bottom: 16),
      itemCount: defaulters.length,
      itemBuilder: (context, index) {
        final defaulter = defaulters[index];

        return NotificationCard(
          name: defaulter.user.name,
          amount: defaulter.payableAmount,
          status: defaulter.isPaid ? 'paid' : 'unpaid',
          day: defaulter.usageDate.day,
          dayOfWeek: _getDayOfWeek(defaulter.usageDate.weekday),
          dayofMonth: _getDayOfMonth(defaulter.usageDate.month),
          onSendReminder: defaulter.isPaid
              ? null
              : () => _sendReminder(context, defaulter.user.id),
        );
      },
    );
  }

  String _getDayOfWeek(int weekday) {
    const days = ['MON', 'TUE', 'WED', 'THU', 'FRI', 'SAT', 'SUN'];
    return days[weekday - 1];
  }

  String _getDayOfMonth(int month) {
    const months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec'
    ];
    return months[month - 1]; // Converts the month number to the month name
  }
}
