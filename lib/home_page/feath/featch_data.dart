import 'dart:io';
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:http/http.dart' as http;
import 'package:path_provider/path_provider.dart';
import 'package:open_filex/open_filex.dart';

// It's highly recommended to use the share_plus package for sharing functionality
// import 'package:share_plus/share_plus.dart';

class UserFilesList extends StatefulWidget {
  final String category;

  const UserFilesList({
    super.key,
    required this.category,
  });

  @override
  State<UserFilesList> createState() => _UserFilesListState();
}

class _UserFilesListState extends State<UserFilesList> {
  // IMPORTANT: Remember to change this IP address
  final String _backendBaseUrl = "http://127.0.0.1:8000"; 
  bool _isLoadingFile = false;
  String _loadingMessage = "";

  Future<void> _downloadAndOpenFile(BuildContext context, Map<String, dynamic> fileData) async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    setState(() {
      _isLoadingFile = true;
      _loadingMessage = "Downloading '${fileData['fileName'] ?? 'file'}'...";
    });
    try {
      final String filename = fileData['fileName'] ?? "unknown_file";
      final idToken = await user.getIdToken();
      final url = '$_backendBaseUrl/files/${user.uid}/$filename';
      final response = await http.get(Uri.parse(url), headers: {'Authorization': 'Bearer $idToken'});
      if (response.statusCode == 200) {
        final bytes = response.bodyBytes;
        final tempDir = await getTemporaryDirectory();
        final filePath = '${tempDir.path}/$filename';
        await File(filePath).writeAsBytes(bytes);
        await OpenFilex.open(filePath);
      } else {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("Error: ${response.statusCode}")));
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("An error occurred: $e")));
    } finally {
      if (mounted) setState(() => _isLoadingFile = false);
    }
  }

  void _showFileOptions(BuildContext context, String docId, Map<String, dynamic> fileData) {
    showModalBottomSheet(
      context: context,
      backgroundColor: const Color(0xFF1E1E1E),
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (context) {
        return Padding(
          padding: const EdgeInsets.symmetric(vertical: 16.0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ListTile(
                leading: const Icon(Icons.share, color: Colors.white70),
                title: const Text('Share', style: TextStyle(color: Colors.white)),
                onTap: () {
                  Navigator.pop(context);
                  _shareFile(fileData);
                },
              ),
              ListTile(
                leading: const Icon(Icons.delete_outline, color: Colors.redAccent),
                title: const Text('Delete', style: TextStyle(color: Colors.redAccent)),
                onTap: () {
                  Navigator.pop(context);
                  _deleteFile(context, docId, fileData['fileName']);
                },
              ),
            ],
          ),
        );
      },
    );
  }

  Future<void> _shareFile(Map<String, dynamic> fileData) async {
    print("Sharing file: ${fileData['fileName']}");
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text("Sharing functionality not yet implemented.")),
    );
  }

  // --- UPDATED DELETE FUNCTION ---
  Future<void> _deleteFile(BuildContext context, String docId, String fileName) async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    final bool? confirmed = await showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: const Color(0xFF1E1E1E),
        title: const Text('Delete File?', style: TextStyle(color: Colors.white)),
        content: Text("Are you sure you want to permanently delete '$fileName'?", style: const TextStyle(color: Colors.white70)),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Cancel')),
          TextButton(onPressed: () => Navigator.pop(context, true), child: const Text('Delete', style: TextStyle(color: Colors.redAccent))),
        ],
      ),
    );

    if (confirmed == true) {
      print("Sending delete request to backend for doc ID: $docId");
      try {
        // 1. Get the user's authentication token to prove who they are.
        final idToken = await user.getIdToken();
        
        // 2. Create the correct URL for the new backend DELETE endpoint.
        final url = Uri.parse('$_backendBaseUrl/files/delete/${user.uid}/$docId');
        
        // 3. Send an authenticated DELETE request to the backend.
        final response = await http.delete(
          url,
          headers: {'Authorization': 'Bearer $idToken'},
        );

        if (!mounted) return;

        // 4. Handle the response from the server.
        if (response.statusCode == 200) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text("'$fileName' deleted successfully."), backgroundColor: Colors.green),
          );
        } else {
          // Show the error message from the backend.
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text("Failed to delete file: ${response.body}"), backgroundColor: Colors.red),
          );
        }
      } catch (e) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("An error occurred: $e"), backgroundColor: Colors.red),
        );
      }
    }
  }

  IconData _getFileIcon(String fileType) {
    if (fileType.startsWith('image/')) return Icons.image_rounded;
    if (fileType == 'application/pdf') return Icons.picture_as_pdf_rounded;
    if (fileType.startsWith('video/')) return Icons.video_collection_rounded;
    return Icons.insert_drive_file_rounded;
  }

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) {
      return const Center(child: Text("Please log in to see files.", style: TextStyle(color: Colors.white70)));
    }

    Query query = FirebaseFirestore.instance
        .collection("Nullspace").doc("users").collection("users")
        .doc(user.uid).collection("files")
        .where('category', isEqualTo: widget.category);

    return Stack(
      children: [
        StreamBuilder<QuerySnapshot>(
          stream: query.snapshots(),
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(child: CircularProgressIndicator(color: Colors.white));
            }
            if (snapshot.hasError) {
              return Center(child: Text("Error: ${snapshot.error}", style: const TextStyle(color: Colors.red)));
            }
            if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
              return const Center(
                child: Text("No files found in this category.", textAlign: TextAlign.center, style: TextStyle(color: Colors.white70, fontSize: 16)),
              );
            }

            final files = snapshot.data!.docs;

            return GridView.builder(
              padding: const EdgeInsets.all(8),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                crossAxisSpacing: 12,
                mainAxisSpacing: 12,
                childAspectRatio: 0.85,
              ),
              itemCount: files.length,
              itemBuilder: (context, index) {
                final fileDoc = files[index];
                final fileData = fileDoc.data() as Map<String, dynamic>;
                final filename = fileData['fileName'] ?? "unknown";
                final type = fileData['type'] ?? "unknown";

                return GestureDetector(
                  onTap: _isLoadingFile ? null : () => _downloadAndOpenFile(context, fileData),
                  child: Card(
                    color: Colors.white.withOpacity(0.05),
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(15),
                      side: BorderSide(color: Colors.white.withOpacity(0.1)),
                    ),
                    child: Stack(
                      children: [
                        Padding(
                          padding: const EdgeInsets.all(12.0),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            crossAxisAlignment: CrossAxisAlignment.center,
                            children: [
                              Icon(_getFileIcon(type), color: Colors.white, size: 50),
                              const SizedBox(height: 12),
                              Text(
                                filename,
                                style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.white, fontSize: 14),
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                textAlign: TextAlign.center,
                              ),
                            ],
                          ),
                        ),
                        Positioned(
                          top: 4,
                          right: 4,
                          child: IconButton(
                            icon: const Icon(Icons.more_vert, color: Colors.white70),
                            onPressed: () => _showFileOptions(context, fileDoc.id, fileData),
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            );
          },
        ),
        if (_isLoadingFile)
          Container(
            color: Colors.black.withOpacity(0.5),
            child: Center(
              child: Container(
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(12)),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const CircularProgressIndicator(),
                    const SizedBox(height: 16),
                    Text(_loadingMessage, textAlign: TextAlign.center, style: const TextStyle(fontSize: 16))
                  ],
                ),
              ),
            ),
          ),
      ],
    );
  }
}
