import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:nullspace/login/auth_services.dart';


class LoginFunction {
  /// Shows a glass‑morphic login dialog that scales gracefully across
  /// phones, tablets, and desktop / web.
  static void showLoginPopup(BuildContext context) {
    final Size screenSize = MediaQuery.of(context).size;
    final double width = screenSize.width;

    // Breakpoints
    const double kMobile = 600;
    const double kTablet = 1024;

    final bool isMobile = width <= kMobile;
    final bool isTablet = width > kMobile && width <= kTablet;

    // Responsive dimensions
    final double dialogWidth =
        isMobile
            ? width *
                0.9 // 90% of screen on phones
            : isTablet
            ? math.min(500, width * 0.8) // cap at 500 on tablets
            : 600; // desktop

    final double dialogHeight =
        isMobile
            ? 320
            : isTablet
            ? 380
            : 400;

    final double horizontalPadding =
        isMobile
            ? 24
            : isTablet
            ? 60
            : 100;

    showDialog(
      context: context,
      barrierDismissible: true,
      builder: (context) {
        return AlertDialog(
          elevation: 0,
          backgroundColor: Colors.transparent,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
          contentPadding: EdgeInsets.zero, // remove default inset padding
          content: ConstrainedBox(
            constraints: BoxConstraints(maxWidth: dialogWidth, maxHeight: dialogHeight),
            child: Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(24),
                color: Colors.white.withOpacity(0.07),
                border: Border.all(color: Colors.white12),
                boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.3), blurRadius: 40, offset: const Offset(0, 20))],
              ),
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: horizontalPadding),
                child: Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      _providerButton(
                        ontap: () {
                          AuthServices.signInWithGoogle(context);
                        },
                        context,
                        asset: 'assets/Google.png',
                        label: 'Continue with Google',
                        isMobile: isMobile,
                      ),
                      const SizedBox(height: 20),
                      Divider(color: Colors.white12),
                      const SizedBox(height: 20),
                      _providerButton(ontap: () {
                        AuthServices.signInWithApple(context);
                      }, context, asset: 'assets/Apple.png', label: 'Continue with Apple', isMobile: isMobile),
                    ],
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  /// Builds a provider login button that stretches full‑width on mobile
  /// and keeps compact spacing on larger screens.
  static Widget _providerButton(BuildContext context, {required String asset, required String label, required bool isMobile, required VoidCallback ontap}) {
    return SizedBox(
      width: double.infinity,
      child: ElevatedButton(
        onPressed: ontap,
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.white,
          foregroundColor: Colors.black,
          padding: EdgeInsets.symmetric(horizontal: isMobile ? 16 : 32, vertical: 18),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          mainAxisSize: MainAxisSize.min,
          children: [
            SizedBox(width: isMobile ? 24 : 30, height: isMobile ? 24 : 30, child: Image.asset(asset)),
            const SizedBox(width: 16),
            Flexible(child: Text(label, style: TextStyle(fontSize: isMobile ? 14 : 16, fontWeight: FontWeight.bold))),
          ],
        ),
      ),
    );
  }
}
