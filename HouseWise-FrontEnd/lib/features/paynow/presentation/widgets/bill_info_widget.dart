import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:intl/intl.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:housewise/services/baseurl.dart';
import 'package:housewise/config/color/color.dart';
import 'package:housewise/config/components/label_value_title.dart';
import 'package:housewise/config/components/rouned_oval_button.dart';
import 'package:housewise/config/screen_sizes/screen_sizes.dart';

class BillInfoCard extends StatefulWidget {
  const BillInfoCard({super.key});

  @override
  State<BillInfoCard> createState() => _BillInfoCardState();
}

class _BillInfoCardState extends State<BillInfoCard> {
  double payableAmount = 0;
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
      final token = prefs.getString('Token');

      if (token == null) {
        print('No token found in SharedPreferences');
        setState(() => isLoading = false);
        return;
      }

      final response = await http.get(
        Uri.parse(url),
        headers: {
          'Authorization': 'Bearer $token',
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
        print('Failed to fetch water usage: ${response.statusCode}');
        setState(() => isLoading = false);
      }
    } catch (e) {
      print('Error: $e');
      setState(() => isLoading = false);
    }
  }

  void _showTransactionDialog() {
    final TextEditingController txnController = TextEditingController();

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Confirm Payment"),
        content: TextField(
          controller: txnController,
          decoration: const InputDecoration(
            labelText: "Enter Transaction ID",
            border: OutlineInputBorder(),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("Cancel"),
          ),
          ElevatedButton(
            onPressed: () {
              String txnId = txnController.text.trim();
              if (txnId.isNotEmpty) {
                Navigator.pop(context);
                confirmTransaction(txnId);
              }
            },
            child: const Text("Confirm"),
          ),
        ],
      ),
    );
  }

  Future<void> confirmTransaction(String txnId) async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('Token');

    if (token == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
            content: Text("User authentication missing. Please login again.")),
      );
      return;
    }

    final url = '$baseUrl/add-transaction';

    try {
      final response = await http.post(
        Uri.parse(url),
        headers: {
          'Authorization': 'Bearer $token',
          'Accept': 'application/json',
          'Content-Type': 'application/json',
        },
        body: json.encode({'transaction_id': txnId}),
      );

      final responseBody = json.decode(response.body);

      if (response.statusCode == 200) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Transaction successful!")),
        );
        fetchWaterUsage(); // Refresh
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
              content: Text(responseBody['message'] ?? 'Transaction failed')),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Error: $e")),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final currentMonthYear = DateFormat("MMMM yyyy").format(DateTime.now());

    return Card(
      color: AppColor.white,
      elevation: 2,
      child: SizedBox(
        height: MediaQuery.of(context).size.height * 0.25,
        width: ScreenSize(context).screenWidth,
        child: Row(
          children: [
            Expanded(
              child: Column(
                children: [
                  const Expanded(
                    child: LabelValueTile(
                      label: "1 Bill Top Up ID",
                      value: "4200003453322",
                    ),
                  ),
                  Expanded(
                    child: LabelValueTile(
                      label: "Issue Date",
                      value: DateFormat("dd-MMMM-yyyy").format(DateTime.now()),
                    ),
                  ),
                  Expanded(
                    child: LabelValueTile(
                      label: "Bill Month",
                      value: currentMonthYear,
                    ),
                  ),
                  Expanded(
                    child: isLoading
                        ? const CircularProgressIndicator()
                        : LabelValueTile(
                            label: "Payable Amount",
                            value: "PKR $payableAmount",
                          ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: Center(
                child: RoundedOvalButton(
                  onPress: _showTransactionDialog,
                  title: "Pay now",
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
