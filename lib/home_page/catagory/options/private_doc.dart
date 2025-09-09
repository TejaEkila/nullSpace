import 'package:flutter/material.dart';
import 'package:nullspace/home_page/feath/featch_data.dart';
 // Make sure this path is correct

class PrivateDocPage extends StatelessWidget {
  const PrivateDocPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        title: const Text("Private Docs", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
        backgroundColor: Colors.black,
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: const Padding(
        padding: EdgeInsets.all(8.0),
        // Here, we reuse your existing list widget and tell it to only show
        // files where the 'category' field in Firestore is 'private_docs'.
        child: UserFilesList(
          category: 'private_docs',
        ),
      ),
    );
  }
}
