import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:nullspace/home_page/upload/upload_files.dart';

// Import the new logic file

// The function now accepts a callback to pass the selected files back
void showUploadOptions(BuildContext context, Function(List<XFile>) onFilesSelected) {
  final uploadManager = UploadManager();

  showModalBottomSheet(
    context: context,
    backgroundColor: Colors.black.withOpacity(0.85),
    shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
    builder: (context) {
      return Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(width: 50, height: 5, decoration: BoxDecoration(color: Colors.white24, borderRadius: BorderRadius.circular(4))),
            const SizedBox(height: 20),
            ListTile(
              leading: const Icon(Icons.image, color: Colors.white),
              title: const Text('Pick from Gallery', style: TextStyle(color: Colors.white)),
              onTap: () async {
                Navigator.pop(context); // Close the sheet first
                final selectedFiles = await uploadManager.pickFromGallery();
                onFilesSelected(selectedFiles); // Use the callback
              },
            ),
            const Divider(color: Colors.white24),
            ListTile(
              leading: const Icon(Icons.folder, color: Colors.white),
              title: const Text('Pick from Files', style: TextStyle(color: Colors.white)),
              onTap: () async {
                Navigator.pop(context); // Close the sheet first
                final selectedFiles = await uploadManager.pickFromFiles();
                onFilesSelected(selectedFiles); // Use the callback
              },
            ),
          ],
        ),
      );
    },
  );
}
