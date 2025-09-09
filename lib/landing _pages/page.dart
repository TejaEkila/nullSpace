import 'package:flutter/material.dart';
import 'package:nullspace/animation/prallex.dart';
import 'package:nullspace/login/login_dialog.dart';


/// Breakpoints
const double kMobileBreakpoint = 600; // ≤ 600 = phones
const double kTabletBreakpoint = 1024; // 601 – 1024 = tablets

class LandingPage extends StatefulWidget {
  const LandingPage({super.key});

  @override
  State<LandingPage> createState() => _LandingPageState();
}

class _LandingPageState extends State<LandingPage> {
  late double _width;
  bool get _isMobile => _width <= kMobileBreakpoint;
  bool get _isTablet => _width > kMobileBreakpoint && _width <= kTabletBreakpoint;

  @override
  Widget build(BuildContext context) {
    _width = MediaQuery.of(context).size.width;

    return Scaffold(
      backgroundColor: const Color(0xFF0D0D0D),
      body: Stack(
        children: [
          _buildBackground(),
          SingleChildScrollView(
            child: Padding(
              padding: EdgeInsets.symmetric(
                horizontal:
                    _isMobile
                        ? 16
                        : _isTablet
                        ? 32
                        : 64,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(height: 30),
                  SizedBox(height: _isMobile ? 16 : 24),
                  _buildHeader(context),
                  _buildHeroSection(context),
                  SizedBox(height: _isMobile ? 40 : 60),
                  _buildFeatureGrid(context),
                  SizedBox(height: _isMobile ? 60 : 80),
                  _buildShowcaseSection(context),
                  SizedBox(height: _isMobile ? 60 : 80),
                  _buildHowItWorks(context),
                  SizedBox(height: _isMobile ? 40 : 60),
                  _buildFinalCTA(context),
                  SizedBox(height: _isMobile ? 40 : 60),
                  buildManifestoScrollSection(),
                  SizedBox(height: _isMobile ? 40 : 60),
                  _buildFooter(context),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  // --------------------------- BACKGROUND --------------------------- //

  Widget _buildBackground() {
    return Positioned.fill(
      child: Container(
        decoration: const BoxDecoration(gradient: LinearGradient(colors: [Color(0xFF0D0D0D), Color(0xFF1E1E1E), Color(0xFF0D0D0D)], begin: Alignment.topCenter, end: Alignment.bottomCenter)),
        child: Stack(
          children: [
            Positioned(top: 150, left: -100, child: AnimatedBlob(child: _circleBlob(Colors.pinkAccent.withOpacity(0.1)))),
            Positioned(bottom: 200, right: -120, child: AnimatedBlob(scale: 1.4, child: _circleBlob(Colors.blueAccent.withOpacity(0.5)))),
            Positioned(bottom: -50, left: 80, child: AnimatedBlob(scale: 1.3, child: _circleBlob(Colors.purpleAccent.withOpacity(0.2)))),
          ],
        ),
      ),
    );
  }

  Widget _circleBlob(Color color) {
    return Container(width: 300, height: 300, decoration: BoxDecoration(shape: BoxShape.circle, color: color, boxShadow: [BoxShadow(color: color, blurRadius: 100, spreadRadius: 50)]));
  }

  // --------------------------- HEADER --------------------------- //

  Widget _buildHeader(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          const Text("Nullspace", style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: Colors.white)),
          GestureDetector(
            onTap: () => LoginFunction.showLoginPopup(context),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
              decoration: BoxDecoration(
                color: Colors.blueAccent.withOpacity(0.15),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.blueAccent.withOpacity(0.4)),
                boxShadow: [BoxShadow(color: Colors.blueAccent.withOpacity(0.2), blurRadius: 12, offset: const Offset(0, 6))],
                // Optional glassmorphic effect:
                backgroundBlendMode: BlendMode.overlay,
              ),
              child: const Text("Login", style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: Colors.blueAccent, letterSpacing: 0.5)),
            ),
          ),
        ],
      ),
    );
  }

  // --------------------------- HERO --------------------------- //

  Widget _buildHeroSection(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 48),
      child:
          _isMobile
              ? Column(crossAxisAlignment: CrossAxisAlignment.start, children: [_heroText(), const SizedBox(height: 32), _heroGraphic()])
              : Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [Expanded(child: _heroText()), const SizedBox(width: 20), _heroGraphic()],
              ),
    );
  }

  Widget _heroText() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          "Your Files.\nYour Keys.\nYour Space.",
          style: TextStyle(
            fontSize:
                _isMobile
                    ? 40
                    : _isTablet
                    ? 56
                    : 64,
            fontWeight: FontWeight.bold,
            color: Colors.white,
            fontFamily: 'OpenSans',
            height: 1.2,
          ),
        ),
        const SizedBox(height: 28),
        Text("A futuristic, private storage vault.\nOnly you hold the key.", style: TextStyle(fontSize: _isMobile ? 16 : 18, color: Colors.white60, height: 1.6)),
        const SizedBox(height: 36),
        ElevatedButton(
          onPressed: () => LoginFunction.showLoginPopup(context),
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.white,
            foregroundColor: Colors.black,
            padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 18),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
          ),
          child: const Text("Get Started →", style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
        ),
      ],
    );
  }

  Widget _heroGraphic() {
    return Container(
      width: _isMobile ? 260 : 300,
      height: _isMobile ? 320 : 400,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        color: Colors.white.withOpacity(0.05),
        border: Border.all(color: Colors.white12),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.3), blurRadius: 40, offset: const Offset(0, 20))],
      ),
      child: const Center(child: Icon(Icons.lock_outline, size: 64, color: Colors.white30)),
    );
  }

  // --------------------------- FEATURES --------------------------- //

  Widget _buildFeatureGrid(BuildContext context) {
    final features = [
      {"icon": Icons.lock, "title": "Encrypted Vault", "desc": "Military-grade AES on-device"},
      {"icon": Icons.visibility_off, "title": "Zero Knowledge", "desc": "We never see your files"},
      {"icon": Icons.share, "title": "Share Securely", "desc": "One-time encrypted links"},
      {"icon": Icons.flash_on, "title": "Ultra Light", "desc": "500MB storage with no tracking"},
    ];

    // For extremely narrow screens use a 1‑column layout.
    final int crossAxisCount =
        _isMobile
            ? 1
            : _isTablet
            ? 2
            : 4;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8),
      child: GridView.builder(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: crossAxisCount, crossAxisSpacing: 20, mainAxisSpacing: 20, childAspectRatio: 1.2),
        itemCount: features.length,
        itemBuilder: (context, i) => _glassCard(features[i]),
      ),
    );
  }

  // --------------------------- MANIFESTO --------------------------- //

  Widget buildManifestoScrollSection() {
    final List<Map<String, String>> manifestoCards = [
      {
        "title": "Escape the Noise.",
        "content":
            "In the void between surveillance and silence,\nthere’s Vaulta — a null space carved in code.\n\nNo ads. No eyes. No algorithms.\nJust encrypted matter floating in your orbit.\n\nHere, you’re not a product. You’re the master key.",
      },
      {
        "title": "You Hold the Cipher.",
        "content":
            "Nullspace doesn’t unlock your data — you do.\nNo backdoors, no master keys, no gatekeepers.\n\nYour files are fragments of light,\nAnd only your key knows the sequence.\n\nThat’s not storage. That’s sovereignty.",
      },
      {
        "title": "Privacy, Not Policy.",
        "content":
            "Privacy isn’t a feature. It’s a foundation.\nNullspace doesn’t toggle it — we’re built on it.\n\nNo tracking. No cookies. No opt-outs.\nJust silence, security, and self-possession.",
      },
      {
        "title": "Your Cloud, Your Gravity.",
        "content": "Your vault isn’t floating somewhere ‘out there’.\nIt orbits around you — encrypted, local, sovereign.\n\nYou control the gravity.\nYou decide what drifts and what anchors.",
      },
      {
        "title": "Built for the Edge.",
        "content":
            "Nullspace lives at the edge — offline-first, device-native.\nNo central point. No corporate tether.\n\nWelcome to the perimeter of the network,\nWhere control is not shared. It’s yours.",
      },
    ];

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 40),
      child: SizedBox(
        height: _isMobile ? 340 : 280, // Allow more height on smaller screens
        child: ListView.separated(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(horizontal: 16),
          itemCount: manifestoCards.length,
          separatorBuilder: (_, __) => const SizedBox(width: 16),
          itemBuilder: (context, index) {
            final card = manifestoCards[index];
            return Container(
              width: _isMobile ? 300 : 380,
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(color: Colors.white.withOpacity(0.03), borderRadius: BorderRadius.circular(20), border: Border.all(color: Colors.white10)),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(card["title"]!, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.white)),
                  const SizedBox(height: 12),
                  Expanded(
                    // <- NEW: Allow expansion inside SizedBox height
                    child: Text(card["content"]!, style: const TextStyle(fontSize: 14, color: Colors.white70, height: 1.6)),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  // --------------------------- GLASS CARD --------------------------- //

  Widget _glassCard(Map feature) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        color: Colors.white.withOpacity(0.05),
        border: Border.all(color: Colors.white10),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.2), blurRadius: 30, offset: const Offset(0, 10))],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(feature['icon'], color: Colors.white, size: 28),
          const SizedBox(height: 16),
          Text(feature['title'], style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.white)),
          const SizedBox(height: 8),
          Text(feature['desc'], style: const TextStyle(color: Colors.white54)),
        ],
      ),
    );
  }

  // --------------------------- SHOWCASE --------------------------- //

  Widget _buildShowcaseSection(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: const [
          Text("Designed for the future", style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: Colors.white)),
          SizedBox(height: 16),
          Text("Crafted with futuristic visuals and modern tech.\nInspired by Apple’s liquid glass design ethos.", style: TextStyle(color: Colors.white60, fontSize: 16)),
        ],
      ),
    );
  }

  // --------------------------- HOW IT WORKS --------------------------- //

  Widget _buildHowItWorks(BuildContext context) {
    final steps = ["🔑 Login securely", "🔐 Upload encrypted file", "📤 Share or keep private"];

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text("How It Works", style: TextStyle(fontSize: 28, color: Colors.white, fontWeight: FontWeight.bold)),
          const SizedBox(height: 24),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: steps.map((s) => Padding(padding: const EdgeInsets.symmetric(vertical: 8.0), child: Text(s, style: const TextStyle(color: Colors.white70, fontSize: 16)))).toList(),
          ),
        ],
      ),
    );
  }

  // --------------------------- FINAL CTA --------------------------- //

  Widget _buildFinalCTA(BuildContext context) {
    return Center(
      child: Column(
        children: [
          const Text("Take control of your data. Forever.", style: TextStyle(fontSize: 24, color: Colors.white, fontWeight: FontWeight.w500)),
          const SizedBox(height: 16),
          ElevatedButton(
            onPressed: () => LoginFunction.showLoginPopup(context),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.white,
              foregroundColor: Colors.black,
              padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            ),
            child: const Text("Start Your Vault", style: TextStyle(fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }

  // --------------------------- FOOTER --------------------------- //

  Widget _buildFooter(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 40),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Divider(color: Colors.white12),
          const SizedBox(height: 20),
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            runSpacing: 20,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: const [
                  Text("Nullspace", style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.white)),
                  SizedBox(height: 8),
                  Text("Your private cloud, reimagined.", style: TextStyle(color: Colors.white60)),
                  SizedBox(height: 16),
                  Text("© 2025 Nullspace Inc. All rights reserved.", style: TextStyle(color: Colors.white38)),
                ],
              ),
              const SizedBox(width: 20),
              _footerSection("Product", [_footerLink("Features", () {}), _footerLink("How it works", () {}), _footerLink("Why Vaulta?", () {})]),
              const SizedBox(width: 20),
              _footerSection("Legal", [_footerLink("Privacy Policy", () {}), _footerLink("Terms & Conditions", () {}), _footerLink("Security", () {})]),
              const SizedBox(width: 20),
              _footerSection("Support", [_footerLink("FAQ", () {}), _footerLink("GitHub", () {}), _footerLink("Contact", () {})]),
            ],
          ),
          const SizedBox(height: 20),
        ],
      ),
    );
  }

  // Helpers – Footer
  Widget _footerSection(String title, List<Widget> links) {
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(title, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w500)), const SizedBox(height: 8), ...links]);
  }

  Widget _footerLink(String label, VoidCallback onTap) {
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      child: GestureDetector(
        onTap: onTap,
        child: Padding(padding: const EdgeInsets.symmetric(vertical: 4), child: Text(label, style: const TextStyle(color: Colors.white60, decoration: TextDecoration.none))),
      ),
    );
  }
}
