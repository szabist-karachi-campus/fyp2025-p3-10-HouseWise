import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:housewise/services/baseurl.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';

import '../../../../config/components/billing_summary_component.dart';
import '../../../../config/color/color.dart';
import '../../../../config/screen_sizes/screen_sizes.dart';
import '../../../../config/textstyles/text_styles.dart';
import '../../bill_view_model/bill_view_model.dart';

class BillingAndPaymentHistory extends StatefulWidget {
  const BillingAndPaymentHistory({super.key});

  @override
  State<BillingAndPaymentHistory> createState() =>
      BillingAndPaymentHistoryState();
}

class BillingAndPaymentHistoryState extends State<BillingAndPaymentHistory> {
  List<BillingModel> _history = [];
  bool _isLoading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    fetchBillingData();
  }

  Future<void> fetchBillingData() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString('Token');

      if (token == null) {
        setState(() {
          _error = 'No token found.';
        });
        return;
      }

      final response = await http.get(
        Uri.parse('$baseUrl/water-usage/history'),
        headers: {
          'Authorization': 'Bearer $token',
          'Accept': 'application/json',
        },
      );

      if (response.statusCode == 200) {
        final List<dynamic> data = json.decode(response.body);
        setState(() {
          _history = data.map((e) => BillingModel.fromJson(e)).toList();
        });
      } else {
        setState(() {
          _error = 'Error: ${response.statusCode}';
        });
      }
    } catch (e) {
      setState(() {
        _error = 'Exception: $e';
      });
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  String _formatDate(String date) {
    final parsed = DateTime.tryParse(date);
    if (parsed == null) return date;
    return "${parsed.day}-${parsed.month}-${parsed.year}";
  }

  String _monthName(int month) {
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
    return months[month - 1];
  }

  Future<void> generatePdf(BuildContext context) async {
    if (_isLoading || _history.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Billing data not available yet.")),
      );
      return;
    }

    final pdf = pw.Document();

    pdf.addPage(
      pw.Page(
        build: (context) {
          return pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              pw.Text('Billing and Payment History',
                  style: pw.TextStyle(
                      fontSize: 24, fontWeight: pw.FontWeight.bold)),
              pw.SizedBox(height: 20),
              ..._history.map((bill) {
                final usageDate = DateTime.tryParse(bill.usageDate);
                final monthYear = usageDate != null
                    ? "${_monthName(usageDate.month)}/${usageDate.year}"
                    : "Unknown Date";

                return pw.Container(
                  margin: const pw.EdgeInsets.only(bottom: 10),
                  padding: const pw.EdgeInsets.all(10),
                  decoration: pw.BoxDecoration(
                    border: pw.Border.all(color: PdfColors.grey),
                    borderRadius: pw.BorderRadius.circular(4),
                  ),
                  child: pw.Column(
                    crossAxisAlignment: pw.CrossAxisAlignment.start,
                    children: [
                      pw.Text("Billing Month: $monthYear"),
                      pw.Text("Billed Amount: ${bill.payableAmount}"),
                      pw.Text("Paid Amount: ${bill.paidAmount}"),
                      pw.Text(
                          "Pay Date: ${bill.paidDate.isNotEmpty ? _formatDate(bill.paidDate) : 'Not Paid'}"),
                    ],
                  ),
                );
              }).toList(),
            ],
          );
        },
      ),
    );

    await Printing.layoutPdf(onLayout: (format) => pdf.save());
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Container(
          height: 50,
          width: ScreenSize(context).screenWidth * 0.9,
          color: AppColor.white,
          child: Center(
            child: Text(
              "BILLING AND PAYMENT HISTORY",
              style: AppTextStyles.largeBold.copyWith(
                fontSize: 18,
                color: AppColor.black.withAlpha(150),
              ),
            ),
          ),
        ),
        if (_isLoading)
          const Padding(
            padding: EdgeInsets.all(16),
            child: CircularProgressIndicator(),
          )
        else if (_error != null)
          Padding(
            padding: const EdgeInsets.all(16),
            child: Text(_error!, style: const TextStyle(color: Colors.red)),
          )
        else if (_history.isEmpty)
          const Padding(
            padding: EdgeInsets.all(16),
            child: Text("No billing history available."),
          )
        else
          ListView.builder(
            padding: const EdgeInsets.symmetric(vertical: 10),
            itemCount: _history.length,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemBuilder: (context, index) {
              final bill = _history[index];
              final usageDate = DateTime.tryParse(bill.usageDate);
              final monthYear = usageDate != null
                  ? "${_monthName(usageDate.month)}/${usageDate.year}"
                  : "Unknown Date";

              return BillingSummary(
                billingMonth: monthYear,
                billedAmount: bill.payableAmount.toString(),
                payDate: bill.paidDate.isNotEmpty
                    ? _formatDate(bill.paidDate)
                    : 'Not Paid',
                paymentAmount: bill.paidAmount,
                backgroundColor:
                    index.isOdd ? AppColor.veryLightAzure : AppColor.white,
              );
            },
          ),
      ],
    );
  }
}
