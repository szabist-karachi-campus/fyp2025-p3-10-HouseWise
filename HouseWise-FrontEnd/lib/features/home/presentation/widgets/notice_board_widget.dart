import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:housewise/services/baseurl.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:housewise/config/color/color.dart';
import 'package:housewise/config/screen_sizes/screen_sizes.dart';
import 'package:housewise/config/textstyles/text_styles.dart';

import '../../../../admin-features/admin-home/presentation/widgets/admin_notice_board_widget.dart';

class NoticeBoard extends StatefulWidget {
  const NoticeBoard({super.key});

  @override
  _NoticeBoardState createState() => _NoticeBoardState();
}

class _NoticeBoardState extends State<NoticeBoard> {
  List<Notice> _notices = [];
  bool _isLoading = true;
  String _errorMessage = '';

  Future<String?> getToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('Token'); // Retrieve the token as a string
  }

  Future<void> _fetchNotices() async {
    final url = Uri.parse("$baseUrl/notice-board");

    try {
      final token = await getToken();
      if (token == null) throw Exception('Token not found');

      final response = await http.get(
        url,
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
      );

      if (response.statusCode == 200) {
        final Map<String, dynamic> data = jsonDecode(response.body);
        final List<dynamic> noticesJson = data['notices'] ?? [];

        setState(() {
          _notices = noticesJson.map((json) => Notice.fromJson(json)).toList();
          _isLoading = false;
        });
      } else if (response.statusCode == 401) {
        throw Exception('Unauthorized: Please login again.');
      } else {
        throw Exception('Failed to load notices');
      }
    } catch (e) {
      setState(() {
        _isLoading = false;
        _errorMessage = e.toString();
      });
    }
  }

  @override
  void initState() {
    super.initState();
    _fetchNotices();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 30),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      height: 150,
      width: ScreenSize(context).screenWidth,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: AppColor.black, width: 1.5),
      ),
      child: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _errorMessage.isNotEmpty
          ? Center(child: Text('Error: $_errorMessage'))
          : _notices.isEmpty
          ? const Center(child: Text('No notices available.'))
          : ListView.builder(
        itemCount: _notices.length,
        itemBuilder: (context, index) {
          return Padding(
            padding: const EdgeInsets.symmetric(vertical: 5.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  _notices[index].title,
                  style: AppTextStyles.largeBold,
                ),
                const SizedBox(height: 5),
                Text(
                  _notices[index].content,
                  maxLines: 4,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(color: Colors.black),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

