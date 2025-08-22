import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:housewise/services/baseurl.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:housewise/admin-components/request_card.dart';

import '../../../../dosmestic/home/presentation/widgets/image_viewer.dart';

class ComplainsList extends StatefulWidget {
  const ComplainsList({super.key});

  @override
  State<ComplainsList> createState() => _ComplainsListState();
}

class _ComplainsListState extends State<ComplainsList> {
  List<MaintenanceRequest> _requests = [];
  bool _loading = true;
  bool _error = false;

  @override
  void initState() {
    super.initState();
    _fetchRequests();
  }

  Future<void> _fetchRequests() async {
    setState(() {
      _loading = true;
      _error = false;
    });

    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString('Token') ?? '';

      final response = await http.get(
        Uri.parse('$baseUrl/maintenance/active-approved'),
        headers: {
          'Authorization': 'Bearer $token',
          'Accept': 'application/json',
        },
      );

      if (response.statusCode == 200) {
        final jsonData = json.decode(response.body);
        final List data = jsonData['data'];

        setState(() {
          _requests =
              data.map((json) => MaintenanceRequest.fromJson(json)).toList();
          _loading = false;
        });
      } else {
        setState(() {
          _error = true;
          _loading = false;
        });
      }
    } catch (e) {
      setState(() {
        _error = true;
        _loading = false;
      });
    }
  }

  Future<String?> _showRemarksDialog(String action) async {
    TextEditingController controller = TextEditingController();

    return showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('$action Remarks'),
        content: TextField(
          controller: controller,
          maxLines: 3,
          decoration: const InputDecoration(
            hintText: 'Enter remarks...',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              if (controller.text.trim().isEmpty) return;
              Navigator.pop(context, controller.text.trim());
            },
            child: const Text('Submit'),
          ),
        ],
      ),
    );
  }

  Future<bool> _updateRequestStatus(
      int index, String status, String remarks) async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('Token') ?? '';

    final id = _requests[index].id;
    final url = '$baseUrl/maintenance-requests/$id/aprove';

    final response = await http.post(
      Uri.parse(url),
      headers: {
        'Authorization': 'Bearer $token',
        'Content-Type': 'application/json',
      },
      body: json.encode({
        'status': status,
        'remarks': remarks,
      }),
    );

    return response.statusCode == 200;
  }

  void _handleApprove(int index) async {
    final remarks = await _showRemarksDialog("Approval");
    if (remarks == null) return;

    bool success = await _updateRequestStatus(index, 'A', remarks);
    if (success) {
      setState(() {
        _requests[index].isResolved = true;
        _requests[index].isApproved = true;
      });
      _showActionSnackbar("Request approved");
    } else {
      _showActionSnackbar("Failed to approve request");
    }
  }

  void _handleReject(int index) async {
    final remarks = await _showRemarksDialog("Rejection");
    if (remarks == null) return;

    bool success = await _updateRequestStatus(index, 'R', remarks);
    if (success) {
      setState(() {
        _requests[index].isResolved = true;
        _requests[index].isApproved = false;
      });
      _showActionSnackbar("Request rejected");
    } else {
      _showActionSnackbar("Failed to reject request");
    }
  }

  void _showActionSnackbar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const Center(child: CircularProgressIndicator());
    }
    if (_error) {
      return Center(
        child: TextButton(
          onPressed: _fetchRequests,
          child: const Text('Error loading requests. Tap to retry.'),
        ),
      );
    }

    return SingleChildScrollView(
      padding: const EdgeInsets.all(12),
      child: Wrap(
        spacing: 12,
        runSpacing: 12,
        children: _requests.asMap().entries.map((entry) {
          final index = entry.key;
          final request = entry.value;

          return SizedBox(
            width: MediaQuery.of(context).size.width * 0.45,
            child: RequestCard(
              request: request,
              onApprove: () => _handleApprove(index),
              onReject: () => _handleReject(index),
              onViewImage: request.imageUrl != null
                  ? () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => FullScreenImageViewer(
                            imageUrl: request.imageUrl!,
                          ),
                        ),
                      );
                    }
                  : null,
            ),
          );
        }).toList(),
      ),
    );
  }
}

class MaintenanceRequest {
  final int? id;
  final String flatNumber;
  final String issueDate;
  final String comments;
  final String? imageUrl;
  bool isResolved;
  bool isApproved;

  MaintenanceRequest({
    this.id,
    required this.flatNumber,
    required this.issueDate,
    required this.comments,
    this.imageUrl,
    required this.isResolved,
    this.isApproved = false,
  });

  factory MaintenanceRequest.fromJson(Map<String, dynamic> json) {
    final imagePath = json['photo_path'];
    final fullImageUrl =
        imagePath != null ? '$baseUrl/storage/$imagePath' : null;

    return MaintenanceRequest(
      id: json['id'],
      flatNumber: json['user']['flat_no'] ?? 'Unknown',
      issueDate:
          DateTime.parse(json['created_at']).toLocal().toString().split(' ')[0],
      comments: json['details'] ?? '',
      imageUrl: fullImageUrl,
      isResolved: json['is_closed'] ?? false,
      isApproved: json['req_status'] == 'A',
    );
  }
}
