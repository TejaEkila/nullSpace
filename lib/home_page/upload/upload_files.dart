import 'package:file_picker/file_picker.dart';
import 'package:image_picker/image_picker.dart';

import 'package:http/http.dart' as http;

// This class will hold all our upload-related logic to keep it organized.
class UploadManager {
  final ImagePicker _picker = ImagePicker();

  // Logic to pick any type of file (PDF, etc.)
  Future<List<XFile>> pickFromFiles() async {
    final result = await FilePicker.platform.pickFiles(allowMultiple: true, type: FileType.any);
    if (result == null || result.files.isEmpty) {
      return []; // Return an empty list if nothing is picked
    }
    // Convert PlatformFile to XFile
    return result.files.map((file) => XFile(file.path!)).toList();
  }

  // Logic to pick multiple images from the gallery
  Future<List<XFile>> pickFromGallery() async {
    // No changes needed here, it already returns the correct type
    return await _picker.pickMultiImage();
  }

  // The final upload function that will be called from the UploadPage
  Future<bool> uploadFiles({
    required List<XFile> files,
    required String category, // We'll use the category string for the request
    required String uid,
  }) async {
    // IMPORTANT: Replace with your actual IP address
    final uri = Uri.parse("http://127.0.0.1:8000/files/upload");
    final request =
        http.MultipartRequest("POST", uri)
          ..fields['uid'] = uid
          ..fields['category'] = category; // Add the category to the request

    for (final fileX in files) {
      request.files.add(await http.MultipartFile.fromPath('files', fileX.path, filename: fileX.name));
    }

    try {
      final response = await request.send();
      if (response.statusCode == 200) {
        print("✅ ${files.length} file(s) uploaded successfully to category '$category'.");
        return true;
      } else {
        final responseBody = await response.stream.bytesToString();
        print("❌ Upload failed: ${response.statusCode}. Body: $responseBody");
        return false;
      }
    } catch (e) {
      print("❌ An error occurred during upload: $e");
      return false;
    }
  }
}
