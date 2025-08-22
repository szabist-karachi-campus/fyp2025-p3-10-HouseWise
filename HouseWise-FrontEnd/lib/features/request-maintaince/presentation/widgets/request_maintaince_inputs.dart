import 'dart:typed_data';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:housewise/services/baseurl.dart';

import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class RequestMaintenanceInputs extends StatefulWidget {
  const RequestMaintenanceInputs({super.key});

  @override
  State<RequestMaintenanceInputs> createState() => _RequestMaintenanceInputsState();
}

class _RequestMaintenanceInputsState extends State<RequestMaintenanceInputs> {
  final TextEditingController _detailsController = TextEditingController();
  PlatformFile? _selectedImage;
  bool _isSubmitting = false;

  Future<void> _pickImage() async {
    final result = await FilePicker.platform.pickFiles(
      type: FileType.image,
      withData: true, // Important to get bytes directly
    );

    if (result != null && result.files.single.bytes != null) {
      setState(() {
        _selectedImage = result.files.single;
      });
    }
  }

  Future<void> _submitMaintenanceRequest() async {
    final details = _detailsController.text.trim();

    if (details.isEmpty || _selectedImage == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Please enter details and select a photo.")),
      );
      return;
    }

    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('Token');
    if (token == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Unauthorized: Please login.")),
      );
      return;
    }

    setState(() => _isSubmitting = true);

    try {
      final uri = Uri.parse("$baseUrl/reqcreate"); // Your API endpoint

      final request = http.MultipartRequest("POST", uri)
        ..headers['Authorization'] = 'Bearer $token'
        ..fields['details'] = details
        ..fields['is_closed'] = '0'; // cannot close on creation

      // Add the file as bytes directly - good for BLOB storage in DB
      if (_selectedImage != null && _selectedImage!.bytes != null) {
        request.files.add(
          http.MultipartFile.fromBytes(
            'photo',               // this name must match Laravel expected input
            _selectedImage!.bytes!,
            filename: _selectedImage!.name,
          ),
        );
      }

      final streamedResponse = await request.send();
      final response = await http.Response.fromStream(streamedResponse);

      if (response.statusCode == 201) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Request submitted successfully!")),
        );
        _detailsController.clear();
        setState(() => _selectedImage = null);
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Failed: ${response.statusCode} ${response.body}")),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Error submitting request: $e")),
      );
    } finally {
      setState(() => _isSubmitting = false);
    }
  }

  Widget _imagePreview() {
    if (_selectedImage != null && _selectedImage!.bytes != null) {
      return Image.memory(_selectedImage!.bytes!, height: 150);
    }
    return SizedBox.shrink();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("Request Maintenance")),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            TextField(
              controller: _detailsController,
              maxLines: 4,
              decoration: InputDecoration(
                labelText: "Maintenance Details",
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 20),
            _imagePreview(),
            ElevatedButton.icon(
              icon: Icon(Icons.upload_file),
              label: Text(_selectedImage == null ? "Upload Photo" : "Change Photo"),
              onPressed: _pickImage,
            ),
            const SizedBox(height: 20),
            _isSubmitting
                ? CircularProgressIndicator()
                : ElevatedButton(
              onPressed: _submitMaintenanceRequest,
              child: Text("Submit Request"),
            ),
          ],
        ),
      ),
    );
  }
}
