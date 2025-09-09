import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:nullspace/home_page/catagory/catagary_upload.dart';
import 'package:nullspace/home_page/catagory/options/casual_doc.dart';
import 'package:nullspace/home_page/catagory/options/health_doc.dart';
import 'package:nullspace/home_page/catagory/options/private_doc.dart';
import 'package:nullspace/landing%20_pages/page.dart';
import 'package:percent_indicator/circular_percent_indicator.dart';
import 'package:percent_indicator/linear_percent_indicator.dart'; // <-- Add this import


// --- NEW, ADVANCED STORAGE WIDGET ---
class StorageBreakdownIndicator extends StatelessWidget {
  const StorageBreakdownIndicator({super.key});

  static const double totalStorage = 500 * 1024 * 1024; // 500 MB in bytes

  // Define a color for each category for a unique look
  static const Map<String, Color> categoryColors = {
    'private_docs': Color.fromARGB(255, 17, 203, 73),
    'health_docs': Color.fromARGB(255, 0, 85, 242),
    'causal_media': Color.fromARGB(255, 255, 128, 0),
    'other': Colors.grey,
  };

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) {
      return const Center(child: Text("Please log in", style: TextStyle(color: Colors.white70)));
    }

    return StreamBuilder<QuerySnapshot>(
      stream: FirebaseFirestore.instance.collection("Nullspace").doc("users").collection("users").doc(user.uid).collection("files").snapshots(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator(color: Colors.white));
        }
        if (snapshot.hasError) {
          return Center(child: Text("Error loading storage data.", style: TextStyle(color: Colors.red.shade300)));
        }
        if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
          return _buildUI(context, 0, {}); // Show empty state
        }

        // --- Calculate total size AND per-category size ---
        Map<String, double> categorySizes = {};
        double totalSize = 0;

        for (var doc in snapshot.data!.docs) {
          final size = (doc.get('size') ?? 0).toDouble();
          final category = doc.get('category') ?? 'other';
          totalSize += size;
          categorySizes.update(category, (value) => value + size, ifAbsent: () => size);
        }

        return _buildUI(context, totalSize, categorySizes);
      },
    );
  }

  Widget _buildUI(BuildContext context, double totalSize, Map<String, double> categorySizes) {
    final percentUsed = (totalSize / totalStorage).clamp(0.0, 1.0);
    final usedMB = (totalSize / (1024 * 1024)).toStringAsFixed(2);

    // Sort categories to show the largest ones first
    final sortedCategories = categorySizes.entries.toList()..sort((a, b) => b.value.compareTo(a.value));

    // Use a Theme to remove the default border from the ExpansionTile
    return Theme(
      data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
      child: ExpansionTile(
        tilePadding: EdgeInsets.zero,
        title: _buildMainCircularIndicator(percentUsed, usedMB),
        children: <Widget>[
          const SizedBox(height: 16),
          // Create a progress bar for each category that has files
          for (var entry in sortedCategories) _buildCategoryProgress(title: _formatCategoryName(entry.key), sizeInBytes: entry.value, color: categoryColors[entry.key] ?? Colors.grey),
        ],
      ),
    );
  }

  // The main circular indicator (the header of the expansion tile)
  Widget _buildMainCircularIndicator(double percent, String usedMB) {
    return Center(
      child: CircularPercentIndicator(
        animationDuration: 2000,
        radius: 100.0,
        lineWidth: 15.0,
        animation: true,
        percent: percent,
        center: Text("${(percent * 100).toStringAsFixed(1)}%", style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 24.0)),
        footer: Padding(padding: const EdgeInsets.only(top: 12.0), child: Text("$usedMB MB / 500 MB Used", style: const TextStyle(color: Colors.white70))),
        circularStrokeCap: CircularStrokeCap.round,
        backgroundColor: const Color.fromARGB(74, 255, 255, 255),
        progressColor: const Color.fromARGB(255, 179, 244, 130),
      ),
    );
  }

  // A helper to build the linear progress bar for each category
  Widget _buildCategoryProgress({required String title, required double sizeInBytes, required Color color}) {
    final percentOfTotal = (sizeInBytes / totalStorage).clamp(0.0, 1.0);
    final sizeInMB = (sizeInBytes / (1024 * 1024)).toStringAsFixed(2);

    return Padding(
      padding: const EdgeInsets.only(bottom: 12.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [Text(title, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w600)), Text("$sizeInMB MB", style: const TextStyle(color: Colors.white70))],
          ),
          const SizedBox(height: 8),
          LinearPercentIndicator(percent: percentOfTotal, lineHeight: 8.0, backgroundColor: Colors.white10, progressColor: color, barRadius: const Radius.circular(4), animation: true),
        ],
      ),
    );
  }

  // Helper to make category names look nice (e.g., 'private_docs' -> 'Private Docs')
  String _formatCategoryName(String categoryId) {
    if (categoryId.isEmpty) return "Other";
    return categoryId.split('_').map((word) => word[0].toUpperCase() + word.substring(1)).join(' ');
  }
}

class Homepage extends StatefulWidget {
  const Homepage({super.key});

  @override
  State<Homepage> createState() => _HomepageState();
}

class _HomepageState extends State<Homepage> {
  User? _user;

  @override
  void initState() {
    super.initState();
    _user = FirebaseAuth.instance.currentUser;
  }

  void _showUserDetailsSheet() async {
    // 1. Make the function async
    if (_user == null) return;

    // 2. Fetch storage data when the sheet is opened
    final snapshot = await FirebaseFirestore.instance.collection("Nullspace").doc("users").collection("users").doc(_user!.uid).collection("files").get();

    double totalSize = 0;
    for (var doc in snapshot.docs) {
      totalSize += (doc.get('size') ?? 0);
    }

    const double totalStorage = 500 * 1024 * 1024;
    // 3. Check if usage is at 95% or more
    final bool needsUpgrade = (totalSize / totalStorage) >= 0.95;

    final email = _user!.email ?? "Not available";
    final name = _user!.displayName ?? "Unnamed User";
    final creationTime = _user!.metadata.creationTime;

    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.black.withOpacity(0.85),
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (context) {
        return Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(child: Container(width: 50, height: 5, decoration: BoxDecoration(color: Colors.white24, borderRadius: BorderRadius.circular(4)))),
              const SizedBox(height: 20),
              Text("Full Name", style: _labelStyle()),
              Text(name, style: _valueStyle()),
              const SizedBox(height: 16),
              Text("Email", style: _labelStyle()),
              Text(email, style: _valueStyle()),
              if (creationTime != null) ...[const SizedBox(height: 16), Text("Joined On", style: _labelStyle()), Text("${creationTime.toLocal().toString().split('.').first}", style: _valueStyle())],
              const SizedBox(height: 24),

              // --- 4. Conditionally show the Upgrade Button ---
              if (needsUpgrade) ...[
                Center(
                  child: ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.blueAccent,
                      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                    icon: const Icon(Icons.upgrade, color: Colors.white),
                    label: const Text("Upgrade Storage", style: TextStyle(color: Colors.white, fontSize: 16)),
                    onPressed: () {
                      // TODO: Implement upgrade logic (e.g., navigate to a payment screen)
                      print("Upgrade button tapped!");
                      Navigator.pop(context);
                    },
                  ),
                ),
                const SizedBox(height: 16),
              ],

              Center(
                child: ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: needsUpgrade ? Colors.white24 : Colors.redAccent, // Muted color if upgrade is shown
                    padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                  icon: const Icon(Icons.logout, color: Colors.white),
                  label: const Text("Logout", style: TextStyle(color: Colors.white, fontSize: 16)),
                  onPressed: _logoutUser,
                ),
              ),
              const SizedBox(height: 16),
            ],
          ),
        );
      },
    );
  }

  void _logoutUser() async {
    await FirebaseAuth.instance.signOut();
    if (!mounted) return;
    Navigator.of(context).pushAndRemoveUntil(MaterialPageRoute(builder: (_) => LandingPage()), (route) => false);
  }

  TextStyle _labelStyle() => const TextStyle(color: Colors.white70, fontSize: 14, fontWeight: FontWeight.w500);
  TextStyle _valueStyle() => const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold);
  String _getInitials(String? nameOrEmail) {
    if (nameOrEmail == null || nameOrEmail.isEmpty) return 'U';
    return nameOrEmail[0].toUpperCase();
  }

  @override
  Widget build(BuildContext context) {
    final displayName = _user?.displayName ?? _user?.email ?? "User";
    final initials = _getInitials(displayName);

    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        centerTitle: false,
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: const Text("NullSpace", style: TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.bold)),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 16.0),
            child: GestureDetector(
              onTap: _showUserDetailsSheet,
              child: Padding(padding: const EdgeInsets.only(right: 16.0), child: CircleAvatar(backgroundColor: Colors.white10, child: Text(initials, style: const TextStyle(color: Colors.white)))),
            ),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            _glassContainer(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text("Welcome,", style: TextStyle(color: Colors.white70, fontSize: 20)),
                  Text(displayName.split('@')[0], style: const TextStyle(color: Colors.white, fontSize: 32, fontWeight: FontWeight.bold)),
                ],
              ),
            ),
            const SizedBox(height: 24),
            _glassContainer(
              // --- REPLACE THE OLD WIDGET WITH THE NEW ONE ---
              child: const StorageBreakdownIndicator(),
            ),
            const SizedBox(height: 24),
            _glassContainer(
              padding: const EdgeInsets.all(8),
              child: GestureDetector(
                onTap: () {
                  Navigator.push(context, MaterialPageRoute(builder: (_) => const UploadPage()));
                },
                child: Container(
                  width: double.infinity,
                  height: 100,
                  decoration: BoxDecoration(color: Colors.transparent, borderRadius: BorderRadius.circular(20)),
                  child: const Center(child: Icon(Icons.upload_file_rounded, size: 40, color: Colors.white)),
                ),
              ),
            ),
            const SizedBox(height: 24),

            // --- UPDATED CATEGORY LAYOUT ---
            Row(
              children: [
                Expanded(
                  child: _buildCategoryFolder(
                    context: context,
                    icon: Icons.lock_outline,
                    title: "Private Docs",
                    borderGradient: const LinearGradient(colors: [Color.fromARGB(255, 34, 35, 36), Color.fromARGB(255, 56, 72, 56)], begin: Alignment.topLeft, end: Alignment.bottomRight),
                    onTap: () {
                      Navigator.push(context, MaterialPageRoute(builder: (context) => const PrivateDocPage()));
                    },
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: _buildCategoryFolder(
                    context: context,
                    icon: Icons.medical_services_outlined,
                    title: "Health Docs",
                    borderGradient: const LinearGradient(colors: [Color.fromARGB(255, 36, 53, 47), Color.fromARGB(255, 24, 35, 57)], begin: Alignment.topLeft, end: Alignment.bottomRight),
                    onTap: () {
                      Navigator.push(context, MaterialPageRoute(builder: (context) => const HealthDocPage()));
                    },
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            _buildCategoryFolder(
              context: context,
              icon: Icons.perm_media_outlined,
              title: "Causal Media",
              borderGradient: const LinearGradient(colors: [Color.fromARGB(255, 51, 42, 43), Color.fromARGB(184, 66, 41, 5)], begin: Alignment.topLeft, end: Alignment.bottomRight),
              onTap: () {
                Navigator.push(context, MaterialPageRoute(builder: (context) => const CausalDocPage()));
              },
            ),
          ],
        ),
      ),
    );
  }

  // This helper remains for the non-gradient containers
  Widget _glassContainer({required Widget child, EdgeInsets? padding}) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(20),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 15.0, sigmaY: 15.0),
        child: Container(
          width: double.infinity,
          padding: padding ?? const EdgeInsets.all(20),
          decoration: BoxDecoration(color: Colors.white.withOpacity(0.1), borderRadius: BorderRadius.circular(20), border: Border.all(color: Colors.white.withOpacity(0.2))),
          child: child,
        ),
      ),
    );
  }

  // --- UPDATED HELPER WIDGET FOR CATEGORY FOLDERS ---
  Widget _buildCategoryFolder({required BuildContext context, required IconData icon, required String title, required Gradient borderGradient, required VoidCallback onTap}) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(2.0), // This padding creates the border width
        decoration: BoxDecoration(
          gradient: borderGradient,
          borderRadius: BorderRadius.circular(22),
          boxShadow: [BoxShadow(color: borderGradient.colors.first.withOpacity(0.4), blurRadius: 10, offset: const Offset(0, 4))],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(20),
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 15.0, sigmaY: 15.0),
            child: Container(
              // Increased vertical padding to make containers taller
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 28),
              decoration: BoxDecoration(
                color: Colors.black.withOpacity(0.5), // Darker glass effect
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center, // Center content for the full-width item
                children: [
                  Icon(icon, color: Colors.white, size: 28),
                  const SizedBox(width: 16),
                  Text(title, textAlign: TextAlign.center, style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w600)),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
