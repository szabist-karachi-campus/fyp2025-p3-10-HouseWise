import 'dart:convert';
import 'package:flutter/material.dart';

import 'package:housewise/data/app_url/app_url.dart';
import 'package:http/http.dart' as http;
import 'package:printing/printing.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:pdf/widgets.dart' as pw;

class PaymentStatusScreen extends StatefulWidget {
  const PaymentStatusScreen({super.key});

  @override
  _PaymentStatusScreenState createState() => _PaymentStatusScreenState();
}

class _PaymentStatusScreenState extends State<PaymentStatusScreen> {
  List<dynamic> users = [];
  Map<int, bool> expandedUser = {};
  Map<int, List<Map<String, dynamic>>> monthlyUsageByUser = {};
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    fetchUsers();
  }

  Future<void> fetchUsers() async {
    try {
      final usageResponse =
          await http.get(Uri.parse("${AppUrl.BASE_URL}/water-usage-all"));
      final paymentResponse = await http
          .get(Uri.parse("${AppUrl.BASE_URL}/getWaterUsageForAllUsers"));

      if (usageResponse.statusCode == 200 &&
          paymentResponse.statusCode == 200) {
        final List usageData = json.decode(usageResponse.body);
        final Map<int, dynamic> paymentDataMap = {
          for (var entry in json.decode(paymentResponse.body)['data'])
            entry['user_id']: entry
        };

        List<dynamic> mergedUsers = usageData.map((user) {
          final userId = user['user_id'];
          final paymentData = paymentDataMap[userId];
          if (paymentData != null) {
            user['is_paid'] = paymentData['is_paid'];
            user['transaction_id'] = paymentData['transaction_id'];
            user['payable_amount'] = paymentData['payable_amount'];
          } else {
            user['is_paid'] = 0;
            user['transaction_id'] = "N/A";
            user['payable_amount'] = 0;
          }
          return user;
        }).toList();

        setState(() {
          users = mergedUsers;
          isLoading = false;
        });
      } else {
        showError("Failed to load data from one or more sources.");
      }
    } catch (e) {
      showError("An error occurred: $e");
    }
  }

  Future<void> fetchMonthlyUsage(int userId) async {
    try {
      final response = await http
          .get(Uri.parse("${AppUrl.BASE_URL}/water-usage-history/$userId"));
      if (response.statusCode == 200) {
        final List raw = json.decode(response.body);
        setState(() {
          monthlyUsageByUser[userId] = raw.map((item) {
            return {
              'month': item['usage_date'].substring(0, 7),
              'usage': item['volume']
            };
          }).toList();
        });
      } else {
        showError("Failed to load monthly usage.");
      }
    } catch (e) {
      showError("An error occurred: $e");
    }
  }

  Future<void> markAsPaid(int userId) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString('Token');

      if (token == null) {
        showError("Authentication token missing. Please login again.");
        return;
      }

      final response = await http.post(
        Uri.parse("${AppUrl.BASE_URL}/water-usage/$userId/pay"),
        headers: {
          'Authorization': 'Bearer $token',
        },
      );

      if (response.statusCode == 200) {
        fetchUsers();
        showSuccess("Marked as paid successfully.");
      } else {
        final data = json.decode(response.body);
        showError(data['message'] ?? "Failed to mark as paid.");
      }
    } catch (e) {
      showError("An error occurred: $e");
    }
  }

  void showError(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message, style: const TextStyle(color: Colors.red)),
      ),
    );
  }

  void showSuccess(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message, style: const TextStyle(color: Colors.green)),
      ),
    );
  }

  Future<void> sendReminder(int userId, String userName) async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('Token');

    if (token == null) {
      showError("Authentication token missing. Please login again.");
      return;
    }

    final response = await http.post(
      Uri.parse("${AppUrl.BASE_URL}/water-usage/$userId/send-reminder"),
      headers: {
        'Authorization': 'Bearer $token',
        'Accept': 'application/json',
      },
    );

    if (response.statusCode == 200) {
      final jsonResponse = json.decode(response.body);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(jsonResponse['message'] ?? 'Reminder sent to $userName',
              style: const TextStyle(color: Colors.orange)),
        ),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Failed to send reminder')),
      );
    }
  }

  Future<void> generatePdfReport() async {
    final pdf = pw.Document();

    for (var user in users) {
      pdf.addPage(
        pw.Page(
          build: (pw.Context context) {
            return pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: [
                pw.Text('Water Usage Report',
                    style: pw.TextStyle(
                        fontSize: 24, fontWeight: pw.FontWeight.bold)),
                pw.SizedBox(height: 20),
                pw.Text('Name: ${user['user_name']}'),
                pw.Text('Flat No: ${user['flat_no']}'),
                pw.Text('Overall Usage: ${user['overall_usage']} L'),
                pw.Text('Monthly Usage: ${user['monthly_usage']} L'),
                pw.Text('Transaction ID: ${user['transaction_id']}'),
                pw.Text('Payable Amount: \$${user['payable_amount']}'),
                pw.Text('Paid: ${user['is_paid'] == 1 ? "Yes" : "No"}'),
                pw.SizedBox(height: 20),
                pw.Divider(),
                pw.Text('End of Report for ${user['user_name']}',
                    style: pw.TextStyle(fontStyle: pw.FontStyle.italic)),
              ],
            );
          },
        ),
      );
    }

    await Printing.layoutPdf(onLayout: (format) async => pdf.save());
  }

  Widget buildMonthlyUsageTable(int userId) {
    final data = monthlyUsageByUser[userId] ?? [];

    if (data.isEmpty) {
      return const Padding(
        padding: EdgeInsets.only(top: 8),
        child: Text("No monthly data available."),
      );
    }

    return Column(
      children: [
        const SizedBox(height: 10),
        Table(
          border: TableBorder.all(color: Colors.grey),
          children: [
            const TableRow(
              decoration: BoxDecoration(color: Colors.grey),
              children: [
                Padding(
                  padding: EdgeInsets.all(8.0),
                  child: Text('Month',
                      style: TextStyle(fontWeight: FontWeight.bold)),
                ),
                Padding(
                  padding: EdgeInsets.all(8.0),
                  child: Text('Usage (L)',
                      style: TextStyle(fontWeight: FontWeight.bold)),
                ),
              ],
            ),
            ...data.map((entry) => TableRow(
                  children: [
                    Padding(
                        padding: const EdgeInsets.all(8.0),
                        child: Text(entry['month'])),
                    Padding(
                        padding: const EdgeInsets.all(8.0),
                        child: Text('${entry['usage']}')),
                  ],
                )),
          ],
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Water Usage Summary"),
        actions: [
          IconButton(
            icon: const Icon(Icons.picture_as_pdf),
            tooltip: 'Generate PDF Report',
            onPressed: generatePdfReport,
          )
        ],
      ),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : ListView.builder(
              itemCount: users.length,
              itemBuilder: (context, index) {
                final user = users[index];
                final int userId = user['user_id'];

                return Card(
                  margin: const EdgeInsets.all(10),
                  child: Padding(
                    padding: const EdgeInsets.all(10.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text("Name: ${user['user_name']}",
                            style: const TextStyle(
                                fontSize: 18, fontWeight: FontWeight.bold)),
                        Text("Flat No: ${user['flat_no']}"),
                        Text("Overall Usage: ${user['overall_usage']}"),
                        //     Text("Monthly Usage: ${user['monthly_usage']}"),
                        Text("Transaction ID: ${user['transaction_id']}"),
                        //   Text("Payable Amount: \$${user['payable_amount']}"),
                        Text(
                            "Payment Status: ${user['is_paid'] == 1 ? "Paid" : "Unpaid"}"),
                        //   Text("Current Flow Rate: ${user['current_flow_rate']}"),
                        const SizedBox(height: 10),
                        ElevatedButton(
                          onPressed: () => markAsPaid(userId),
                          style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.green),
                          child: const Text("Mark as Paid"),
                        ),
                        const SizedBox(height: 10),
                        ElevatedButton(
                          onPressed: () =>
                              sendReminder(user['user_id'], user['user_name']),
                          style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.orange),
                          child: const Text("Send Reminder"),
                        ),
                        const SizedBox(height: 10),
                        //   ElevatedButton(
                        //     onPressed: () async {
                        //       setState(() {
                        //         expandedUser[userId] =
                        //             !(expandedUser[userId] ?? false);
                        //       });
                        //       if (expandedUser[userId] == true &&
                        //           !monthlyUsageByUser.containsKey(userId)) {
                        //         await fetchMonthlyUsage(userId);
                        //       }
                        //     },
                        //     style: ElevatedButton.styleFrom(
                        //         backgroundColor: Colors.blueAccent),
                        //     child: Text(expandedUser[userId] == true
                        //         ? "Hide Monthly Usage"
                        //         : "View Monthly Usage"),
                        //   ),
                        //   if (expandedUser[userId] == true)
                        //     buildMonthlyUsageTable(userId),
                      ],
                    ),
                  ),
                );
              },
            ),
    );
  }
}
