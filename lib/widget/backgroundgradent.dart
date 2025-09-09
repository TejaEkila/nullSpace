import 'package:flutter/material.dart';

Widget BackGroundGradient() {
  return Container(
    decoration: const BoxDecoration(
      gradient: LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          Color(0xFFE6F0FF), // Soft morning sky blue
          Color(0xFFB3D8FF), // Light calm sky
          Color(0xFF80C1FF), // Balanced sky blue
          Color(0xFF4DA6FF), // Deeper sky gradient
        ],
        stops: [0.0, 0.4, 0.75, 1.0],
      ),
    ),
  );
}
