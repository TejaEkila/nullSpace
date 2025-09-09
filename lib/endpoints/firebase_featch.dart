import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

Future<List<Map<String, dynamic>>> fetchUserFiles() async {
  final user = FirebaseAuth.instance.currentUser;
  if (user == null) return [];

  final snapshot = await FirebaseFirestore.instance.collection("Nullspace").doc("users").collection("users").doc(user.uid).collection("files").orderBy("uploadedAt", descending: true).get();

  return snapshot.docs.map((doc) => doc.data()).toList();
}
