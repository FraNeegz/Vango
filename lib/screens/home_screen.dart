import 'package:flutter/material.dart';
import 'package:vangowebsite/widgets/footer_section.dart';
import '../widgets/hero_section.dart';
import '../widgets/feature_grid.dart';
import '../widgets/apply_terminal_section.dart';
import '../widgets/download_app_section.dart';
import '../widgets/custom_navbar.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final ScrollController _scrollController = ScrollController();
  final GlobalKey _featureKey = GlobalKey();

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  void _scrollToFeature() {
    final ctx = _featureKey.currentContext;
    if (ctx != null) {
      Scrollable.ensureVisible(
        ctx,
        duration: const Duration(milliseconds: 800),
        curve: Curves.easeInOut,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Scrollbar(
        controller: _scrollController,
        thumbVisibility: true,
        thickness: 6,
        radius: const Radius.circular(10),
        child: SingleChildScrollView(
          controller: _scrollController,
          child: Column(
            children: [
              const CustomNavbar(currentRoute: '/'),

              // 🔽 Pass callback to HeroSection
              HeroSection(onScrollDown: _scrollToFeature),

              // Feature section with key
              _buildSection(const FeatureGrid(), key: _featureKey),

              _buildSection(const ApplyTerminalSection()),
              _buildSection(const DownloadAppSection()),
              const SizedBox(height: 20),
              const FooterSection(),
            ],
          ),
        ),
      ),
    );
  }

  /// Wrap each section for consistent max-width + padding
  Widget _buildSection(Widget child, {Key? key}) {
    return LayoutBuilder(
      key: key,
      builder: (context, constraints) {
        double horizontalPadding =
            constraints.maxWidth > 1000 ? 80 : 20; // responsive padding
        return Container(
          constraints: const BoxConstraints(maxWidth: 1400),
          padding: EdgeInsets.symmetric(vertical: 40, horizontal: horizontalPadding),
          alignment: Alignment.center,
          child: child,
        );
      },
    );
  }
}
