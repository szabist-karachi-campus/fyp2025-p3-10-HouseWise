import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

import '../../../../admin-features/manage-complaints/presentation/widgets/req_grid_widget.dart';
import '../../../../services/baseurl.dart';
import '../../../components/domestic_request_card.dart';
import 'image_viewer.dart';

class DomesticComplainsList extends StatefulWidget {
  const DomesticComplainsList({super.key});

  @override
  State<DomesticComplainsList> createState() => _DomesticComplainsListState();
}

class _DomesticComplainsListState extends State<DomesticComplainsList> {
  bool _isLoading = true;
  bool _isClosing = false;
  List<dynamic> _reports = [];



  @override
  void initState() {
    super.initState();
    fetchReports();
  }

  Future<void> fetchReports() async {
    setState(() {
      _isLoading = true;
    });

    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString('Token') ?? '';

      final response = await http.get(
        Uri.parse('$baseUrl/maintenance-request'),
        headers: {'Authorization': 'Bearer $token'},
      );

      if (response.statusCode == 200) {
        final decoded = jsonDecode(response.body);
        final allReports = decoded['data'] as List;

        _reports = allReports
            .where((r) => r['req_status'] == 'A' && r['is_closed'] == false)
            .toList();
      } else {
        print('Failed to fetch reports');
      }
    } catch (e) {
      print('Error: $e');
    }

    setState(() {
      _isLoading = false;
    });
  }

  void _showActionSnackbar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), duration: const Duration(seconds: 2)),
    );
  }

  Future<void> _closeRequestWithRemarks(int requestId) async {
    String? remarks = await showDialog<String>(
      context: context,
      builder: (context) {
        String input = '';
        return AlertDialog(
          title: const Text('Enter Remarks'),
          content: TextField(
            autofocus: true,
            decoration: const InputDecoration(hintText: 'Remarks'),
            onChanged: (value) => input = value,
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () {
                if (input.trim().isEmpty) return;
                Navigator.pop(context, input.trim());
              },
              child: const Text('Submit'),
            ),
          ],
        );
      },
    );

    if (remarks == null || remarks.isEmpty) return;

    setState(() {
      _isClosing = true;
    });

    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString('Token') ?? '';

      final url = Uri.parse('$baseUrl/maintenance-requests/$requestId/close');

      final response = await http.post(
        url,
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
        body: jsonEncode({'remarks': remarks}),
      );

      if (response.statusCode == 200) {
        _showActionSnackbar('Request closed successfully.');
        await fetchReports();
      } else {
        final errorMsg = jsonDecode(response.body)['message'] ?? 'Failed to close request';
        _showActionSnackbar(errorMsg);
      }
    } catch (e) {
      _showActionSnackbar('Error: $e');
    } finally {
      setState(() {
        _isClosing = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading || _isClosing) {
      return const Center(child: CircularProgressIndicator());
    }

    if (_reports.isEmpty) {
      return const Center(child: Text("No maintenance complaints found."));
    }

    return GridView.builder(
      shrinkWrap: true,
      padding: const EdgeInsets.all(8),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        childAspectRatio: 0.7,
        crossAxisSpacing: 8,
        mainAxisSpacing: 8,
      ),
      itemCount: _reports.length,
      itemBuilder: (context, index) {
        final report = _reports[index];
        final user = report['user'];
        final photoUrl = report['photo_path'] != null
            ? '$baseUrl/storage/${report['photo_path']}'
            : null;

        return GestureDetector(
          onTap: photoUrl != null
              ? () => Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) =>
                  FullScreenImageViewer(imageUrl: photoUrl),
            ),
          )
              : null,
          child: DomesticRequestCard(
            request: MaintenanceRequest(
              flatNumber: user?['flat_no'] ?? 'N/A',
              issueDate: report['created_at'],
              comments: report['details'] ?? 'No details',
              isResolved: report['is_closed'] ?? false,
            ),
            onApprove: () {
              if (report['is_closed'] == true) {
                _showActionSnackbar('Request is already closed.');
                return;
              }
              _closeRequestWithRemarks(report['id']);
            },
            onReject: () {},
          ),
        );
      },
    );
  }
}
