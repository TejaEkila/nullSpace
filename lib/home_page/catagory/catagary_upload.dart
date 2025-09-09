import 'dart:io';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import 'package:http/http.dart' as http;
import 'package:nullspace/home_page/upload/bottomsheet_files.dart'; // <-- Add this import for HTTP requests
// Your bottom sheet import

// Enum to represent the different upload categories
enum UploadCategory { none, private, health, media }

extension UploadCategoryExtension on UploadCategory {
  String get name {
    switch (this) {
      case UploadCategory.private:
        return 'private_docs';
      case UploadCategory.health:
        return 'health_docs';
      case UploadCategory.media:
        return 'causal_media';
      default:
        return 'none';
    }
  }
}

class UploadPage extends StatefulWidget {
  const UploadPage({super.key});

  @override
  State<UploadPage> createState() => _UploadPageState();
}

class _UploadPageState extends State<UploadPage> {
  List<XFile> _selectedFiles = [];
  UploadCategory _selectedCategory = UploadCategory.none;
  bool _isUploading = false;

  // This function is the callback that receives files from the bottom sheet
  void _onFilesSelected(List<XFile> files) {
    if (files.isNotEmpty) {
      setState(() {
        for (var file in files) {
          if (!_selectedFiles.any((element) => element.path == file.path)) {
            _selectedFiles.add(file);
          }
        }
      });
    }
  }

  void _removeImage(int index) {
    setState(() => _selectedFiles.removeAt(index));
  }

  // --- MODIFIED UPLOAD FUNCTION ---
  // This function now contains the logic to send data to your backend.
  Future<void> _handleUpload() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    if (_selectedFiles.isEmpty || _selectedCategory == UploadCategory.none) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Please select files and a category.")));
      return;
    }

    setState(() => _isUploading = true);

    // --- Direct Backend Communication Logic ---
    // IMPORTANT: Replace with your actual IP address
    final uri = Uri.parse("http://127.0.0.1:8000/files/upload");
    final request =
        http.MultipartRequest("POST", uri)
          ..fields['uid'] = user.uid
          ..fields['category'] = _selectedCategory.name; // Add the category name

    for (final fileX in _selectedFiles) {
      request.files.add(await http.MultipartFile.fromPath('files', fileX.path, filename: fileX.name));
    }

    bool success = false;
    try {
      final response = await request.send();
      if (response.statusCode == 200) {
        print("✅ Upload successful.");
        success = true;
      } else {
        final responseBody = await response.stream.bytesToString();
        print("❌ Upload failed: ${response.statusCode}. Body: $responseBody");
        success = false;
      }
    } catch (e) {
      print("❌ An error occurred during upload: $e");
      success = false;
    }
    // --- End of Backend Logic ---

    if (!mounted) return;
    setState(() => _isUploading = false);

    if (success) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Upload Complete!"), backgroundColor: Colors.green));
      Navigator.pop(context); // Go back after successful upload
    } else {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Upload Failed. Please try again."), backgroundColor: Colors.red));
    }
  }

  @override
  Widget build(BuildContext context) {
    final bool isReadyForUpload = _selectedFiles.isNotEmpty && _selectedCategory != UploadCategory.none;

    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        title: const Text("Select and Categorize", style: TextStyle(color: Colors.white)),
        backgroundColor: Colors.transparent,
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: Stack(
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                AnimatedContainer(
                  duration: const Duration(milliseconds: 300),
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(color: const Color(0x11FFFFFF), borderRadius: BorderRadius.circular(20), border: Border.all(color: const Color(0x33FFFFFF))),
                  child:
                      _selectedFiles.isEmpty
                          ? GestureDetector(
                            onTap: () => showUploadOptions(context, _onFilesSelected),
                            child: Container(
                              height: 126,
                              color: Colors.transparent,
                              child: const Center(
                                child: Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Icon(Icons.add_photo_alternate_outlined, color: Color(0x66FFFFFF), size: 40),
                                    SizedBox(height: 8),
                                    Text("Tap to select files", style: TextStyle(color: Color(0x66FFFFFF))),
                                  ],
                                ),
                              ),
                            ),
                          )
                          : _buildSelectedFilesPreview(),
                ),
                const SizedBox(height: 24),
                _buildSectionHeader("Choose a Category"),
                const SizedBox(height: 12),
                Row(
                  children: [
                    _buildCategoryButton(icon: Icons.lock_outline, label: "Private Doc", category: UploadCategory.private),
                    _buildCategoryButton(icon: Icons.medical_services_outlined, label: "Health Doc", category: UploadCategory.health),
                    _buildCategoryButton(icon: Icons.perm_media_outlined, label: "Causal Media", category: UploadCategory.media),
                  ],
                ),
                const Spacer(),
                ElevatedButton(
                  onPressed: isReadyForUpload && !_isUploading ? _handleUpload : null,
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    backgroundColor: const Color(0xFFFFFFFF),
                    disabledBackgroundColor: const Color(0x33FFFFFF),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                  ),
                  child: _isUploading ? const CircularProgressIndicator(color: Colors.black) : const Text("Done", style: TextStyle(color: Colors.black, fontSize: 18, fontWeight: FontWeight.bold)),
                ),
                const SizedBox(height: 32),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSelectedFilesPreview() {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 4, crossAxisSpacing: 8, mainAxisSpacing: 8),
          itemCount: _selectedFiles.length,
          itemBuilder: (context, index) {
            return Stack(
              clipBehavior: Clip.none,
              children: [
                ClipRRect(borderRadius: BorderRadius.circular(12), child: Image.file(File(_selectedFiles[index].path), fit: BoxFit.cover, width: double.infinity, height: double.infinity)),
                Positioned(
                  top: -10,
                  right: -10,
                  child: GestureDetector(
                    onTap: () => _removeImage(index),
                    behavior: HitTestBehavior.translucent,
                    child: Container(
                      padding: const EdgeInsets.all(6),
                      decoration: const BoxDecoration(color: Colors.black87, shape: BoxShape.circle),
                      child: const Icon(Icons.close, color: Colors.white, size: 16),
                    ),
                  ),
                ),
              ],
            );
          },
        ),
        if (_selectedFiles.isNotEmpty) ...[
          const SizedBox(height: 12),
          TextButton.icon(
            onPressed: () => showUploadOptions(context, _onFilesSelected),
            icon: const Icon(Icons.add, color: Color(0x66FFFFFF)),
            label: const Text("Add more", style: TextStyle(color: Color(0x66FFFFFF))),
          ),
        ],
      ],
    );
  }

  Widget _buildSectionHeader(String title) => Text(title, style: const TextStyle(color: Color(0x66FFFFFF), fontSize: 16, fontWeight: FontWeight.w600));

  Widget _buildCategoryButton({required IconData icon, required String label, required UploadCategory category}) {
    final bool isSelected = _selectedCategory == category;
    return Expanded(
      child: GestureDetector(
        onTap: () => setState(() => _selectedCategory = category),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          margin: const EdgeInsets.symmetric(horizontal: 4),
          padding: const EdgeInsets.symmetric(vertical: 16),
          decoration: BoxDecoration(
            color: isSelected ? const Color(0xFFFFFFFF) : const Color(0x11FFFFFF),
            borderRadius: BorderRadius.circular(15),
            border: Border.all(color: isSelected ? const Color(0xFFFFFFFF) : const Color(0x33FFFFFF)),
          ),
          child: Column(
            children: [
              Icon(icon, color: isSelected ? Colors.black : const Color(0x66FFFFFF), size: 28),
              const SizedBox(height: 8),
              Text(label, textAlign: TextAlign.center, style: TextStyle(color: isSelected ? Colors.black : const Color(0x66FFFFFF), fontWeight: FontWeight.bold)),
            ],
          ),
        ),
      ),
    );
  }
}
