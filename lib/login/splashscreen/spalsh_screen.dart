import 'dart:async';
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:nullspace/home_page/homepage.dart';
import 'package:nullspace/landing%20_pages/page.dart';



class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    _navigate();
  }

Future<void> _navigate() async {
  await Future.delayed(const Duration(seconds: 2)); // Splash delay

  final user = FirebaseAuth.instance.currentUser;

  if (user != null) {
    Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => const Homepage()));
  } else {
    Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => const LandingPage()));
  }
}


  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      backgroundColor: Colors.black87,
      body: Center(
        child: Text(
          'SolidPod',
          style: TextStyle(color: Colors.white, fontSize: 32, fontWeight: FontWeight.bold),
        ),
      ),
    );
  }
}
