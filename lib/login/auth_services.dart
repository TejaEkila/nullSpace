import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:nullspace/home_page/homepage.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sign_in_with_apple/sign_in_with_apple.dart';

import 'package:intl/intl.dart';

class AuthServices {
  static final _firebaseAuth = FirebaseAuth.instance;
  static final _firestore = FirebaseFirestore.instance;

  static Future<void> signInWithGoogle(BuildContext context) async {
    try {
      final googleUser = await GoogleSignIn(scopes: ['email']).signIn();
      if (googleUser == null) return;

      final googleAuth = await googleUser.authentication;
      final credential = GoogleAuthProvider.credential(
        accessToken: googleAuth.accessToken,
        idToken: googleAuth.idToken,
      );

      final userCredential = await _firebaseAuth.signInWithCredential(credential);
      final user = userCredential.user;
      if (user == null) throw Exception("User is null");

      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool("statuslog", true);

      final nameParts = user.displayName?.split(' ') ?? [];
      final firstName = nameParts.isNotEmpty ? nameParts.first : '';
      final lastName = nameParts.length > 1 ? nameParts.sublist(1).join(' ') : '';

      await _firestore.collection("Nullspace").doc("users").collection("users").doc(user.uid).set({
        'uid': user.uid,
        'email': user.email ?? '',
        'firstName': firstName,
        'lastName': lastName,
        'fullName': user.displayName ?? '',
        'provider': 'google',
        'createdAt': FieldValue.serverTimestamp(),
        'joinDate': DateFormat.yMMMd().format(DateTime.now()),
        'isActive': true,
      }, SetOptions(merge: true));

      if (!context.mounted) return;
      Navigator.pushAndRemoveUntil(context, MaterialPageRoute(builder: (_) => const Homepage()), (route) => false);
    } catch (e) {
      debugPrint("Google Sign-In Error: $e");
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("Google sign-in failed: $e")));
      }
    }
  }

  static Future<void> signInWithApple(BuildContext context) async {
    try {
      final appleCredential = await SignInWithApple.getAppleIDCredential(
        scopes: [AppleIDAuthorizationScopes.email, AppleIDAuthorizationScopes.fullName],
      );

      if (appleCredential.identityToken == null) {
        throw FirebaseAuthException(code: "ERROR_MISSING_ID_TOKEN", message: "Missing identity token from Apple");
      }

      final oAuthCredential = OAuthProvider("apple.com").credential(
        idToken: appleCredential.identityToken!,
        accessToken: appleCredential.authorizationCode,
      );

      final userCredential = await _firebaseAuth.signInWithCredential(oAuthCredential);
      final user = userCredential.user;
      if (user == null) throw Exception("User is null");

      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool("statuslog", true);

      String fullName = '${appleCredential.givenName ?? ''} ${appleCredential.familyName ?? ''}'.trim();
      String email = appleCredential.email ?? user.email ?? '';

      if (appleCredential.givenName != null || appleCredential.familyName != null) {
        await prefs.setString('fullName', fullName);
      } else {
        fullName = prefs.getString('fullName') ?? user.displayName ?? '';
      }

      if (appleCredential.email != null) {
        await prefs.setString('appleEmail', email);
      } else {
        email = prefs.getString('appleEmail') ?? email;
      }

      final nameParts = fullName.split(' ');
      final firstName = nameParts.isNotEmpty ? nameParts.first : '';
      final lastName = nameParts.length > 1 ? nameParts.sublist(1).join(' ') : '';

      if (fullName.isNotEmpty && (user.displayName == null || user.displayName!.isEmpty)) {
        await user.updateDisplayName(fullName);
      }

      await _firestore.collection("Nullspace").doc("users").collection("users").doc(user.uid).set({
        'uid': user.uid,
        'email': email,
        'firstName': firstName,
        'lastName': lastName,
        'fullName': fullName,
        'provider': 'apple',
        'createdAt': FieldValue.serverTimestamp(),
        'joinDate': DateFormat.yMMMd().format(DateTime.now()),
        'isActive': true,
      }, SetOptions(merge: true));

      if (!context.mounted) return;
      Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => const Homepage()));
    } catch (e, stack) {
      debugPrint("Apple Sign-In Error: $e");
      debugPrint("Stack Trace:\n$stack");

      if (context.mounted) {
        showDialog(
          context: context,
          builder: (_) => AlertDialog(
            title: const Text("Sign-In Failed"),
            content: Text("Apple Sign-In failed. Please try again.\n\n$e"),
            actions: [TextButton(onPressed: () => Navigator.pop(context), child: const Text("OK"))],
          ),
        );
      }
    }
  }

  static Future<void> setActiveStatus(bool isActive) async {
    String? userId = FirebaseAuth.instance.currentUser?.uid;
    if (userId == null) return;

    await FirebaseFirestore.instance.collection("soilpods").doc("users").collection("users").doc(userId).update({
      'isActive': isActive,
      'lastActive': FieldValue.serverTimestamp(),
    });
  }
}
