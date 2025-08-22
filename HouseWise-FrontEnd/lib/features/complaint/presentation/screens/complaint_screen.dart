import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';

import '../../../../services/baseurl.dart';

class ComplaintScreen extends StatefulWidget {
  @override
  _ComplaintScreenState createState() => _ComplaintScreenState();
}

class _ComplaintScreenState extends State<ComplaintScreen> {
  List<dynamic> complaints = [];
  bool isLoading = true;
  String errorMessage = '';

  @override
  void initState() {
    super.initState();
    fetchComplaints();
  }

  Future<void> fetchComplaints() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString('Token') ?? '';

      final response = await http.get(
        Uri.parse('$baseUrl/maintenance-request'),
        headers: {
          'Authorization': 'Bearer $token',
          'Accept': 'application/json',
        },
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        setState(() {
          complaints = data['data'];
          isLoading = false;
        });
      } else {
        setState(() {
          isLoading = false;
          errorMessage = 'Failed to load complaints: ${response.statusCode}';
        });
      }
    } catch (e) {
      setState(() {
        isLoading = false;
        errorMessage = 'Error fetching complaints: $e';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Complaint Status'),
        centerTitle: true,
      ),
      body: isLoading
          ? Center(child: CircularProgressIndicator())
          : errorMessage.isNotEmpty
              ? Center(child: Text(errorMessage))
              : complaints.isEmpty
                  ? Center(child: Text('No complaints found'))
                  : ListView.builder(
                      padding: EdgeInsets.all(
                          MediaQuery.of(context).size.width * 0.04),
                      itemCount: complaints.length,
                      itemBuilder: (context, index) {
                        final complaint = complaints[index];
                        return Card(
                          elevation: 4,
                          margin: EdgeInsets.only(bottom: 16),
                          child: Padding(
                            padding: EdgeInsets.all(
                                MediaQuery.of(context).size.width * 0.04),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    Text(
                                      'Complaint #${complaint['id']}',
                                      style: TextStyle(
                                        fontSize: 18,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                    Chip(
                                      label: Text(
                                        complaint['req_status'] == 'R'
                                            ? 'Rejected'
                                            : (complaint['is_closed']
                                                ? 'Closed'
                                                : 'Open'),
                                        style: TextStyle(color: Colors.white),
                                      ),
                                      backgroundColor:
                                          complaint['req_status'] == 'R'
                                              ? Colors.red
                                              : (complaint['is_closed']
                                                  ? Colors.green
                                                  : Colors.orange),
                                    ),
                                  ],
                                ),
                                SizedBox(height: 8),
                                Text(
                                  'Details: ${complaint['details']}',
                                  style: TextStyle(fontSize: 16),
                                ),
                                SizedBox(height: 8),
                                if (complaint['remarks'] != null)
                                  Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        'Remarks:',
                                        style: TextStyle(
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                      Text(complaint['remarks']),
                                      SizedBox(height: 8),
                                    ],
                                  ),
                                Text(
                                  'Submitted by: ${complaint['user']['name']} (Flat ${complaint['user']['flat_no']})',
                                  style: TextStyle(color: Colors.grey),
                                ),
                                SizedBox(height: 8),
                                Text(
                                  'Submitted on: ${DateTime.parse(complaint['created_at']).toLocal()}',
                                  style: TextStyle(color: Colors.grey),
                                ),
                                if (complaint['photo_path'] != null) ...[
                                  SizedBox(height: 16),
                                  // Text(
                                  //   'Attached Photo:',
                                  //   style: TextStyle(fontWeight: FontWeight.bold),
                                  // ),
                                  // SizedBox(height: 8),
                                  // Image.network(
                                  //   '$baseUrl/${complaint['photo_path']}',
                                  //   // headers: {
                                  //   //   'Authorization': 'Bearer $token',
                                  //   // },
                                  //   height: MediaQuery.of(context).size.height * 0.25,

                                  //   fit: BoxFit.cover,
                                  //   errorBuilder: (context, error, stackTrace) {
                                  //     return Container(
                                  //       height: MediaQuery.of(context).size.height * 0.25,

                                  //       color: Colors.grey[200],
                                  //       child: Center(
                                  //         child: Icon(Icons.broken_image),
                                  //       ),
                                  //     );
                                  //   },
                                  // ),
                                ],
                              ],
                            ),
                          ),
                        );
                      },
                    ),
    );
  }
}
