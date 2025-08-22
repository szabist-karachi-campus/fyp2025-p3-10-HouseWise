import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:housewise/services/baseurl.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';  // <-- import this
import 'package:housewise/config/components/summary_card.dart';

class AmountDue extends StatefulWidget {
  const AmountDue({super.key});

  @override
  State<AmountDue> createState() => _AmountDueState();
}

class _AmountDueState extends State<AmountDue> {
  double? payableAmount;
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    fetchWaterUsage();
  }

  Future<void> fetchWaterUsage() async {
    var url = '$baseUrl/water-usage';

    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString('Token');  // Adjust the key if yours is different

      if (token == null) {
        print('No token found in SharedPreferences');
        setState(() => isLoading = false);
        return;
      }

      final response = await http.get(
        Uri.parse(url),
        headers: {
          'Authorization': 'Bearer $token',   // Add Bearer token here
          'Accept': 'application/json',
        },
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        setState(() {
          payableAmount = (data['payable_amount'] ?? 0).toDouble();
          isLoading = false;
        });
      } else {
        print('Failed to fetch water usage, status code: ${response.statusCode}');
        setState(() => isLoading = false);
      }
    } catch (e) {
      print('Error fetching data: $e');
      setState(() => isLoading = false);
    }
  }

  String _monthName(int month) {
    const months = [
      "Jan", "Feb", "Mar", "Apr", "May", "Jun",
      "Jul", "Aug", "Sep", "Oct", "Nov", "Dec"
    ];
    return months[month - 1];
  }

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final dueDate = "30-${_monthName(now.month)}-${now.year}";

    return Row(
      children: [
        SummaryCard(
          title: "AMOUNT PAYABLE",
          label: "PKR",
          description: isLoading
              ? 'Loading...'
              : payableAmount?.toStringAsFixed(2) ?? '0.00',
        ),
        Expanded(
          child: SummaryCard(
            title: "Due Date",
            label: "30",
            description: dueDate,
          ),
        ),
      ],
    );
  }
}
