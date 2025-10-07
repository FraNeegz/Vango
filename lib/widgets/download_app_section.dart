import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:visibility_detector/visibility_detector.dart';
import '../theme/app_colors.dart';

class DownloadAppSection extends StatefulWidget {
  const DownloadAppSection({super.key});

  @override
  State<DownloadAppSection> createState() => _DownloadAppSectionState();
}

class _DownloadAppSectionState extends State<DownloadAppSection> {
  bool _isVisible = false;
  bool _isHovering = false;

  @override
  Widget build(BuildContext context) {
    return VisibilityDetector(
      key: const Key("download-app-section"),
      onVisibilityChanged: (info) {
        if (info.visibleFraction > 0.3 && !_isVisible) {
          setState(() => _isVisible = true);
        }
      },
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 40, horizontal: 20),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.15),
              blurRadius: 20,
              offset: const Offset(0, 8),
            ),
          ],
          gradient: const LinearGradient(
            colors: [AppColors.primaryBlue, AppColors.secondaryBlue],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        padding: const EdgeInsets.symmetric(vertical: 120, horizontal: 32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            // Title
            const Text(
              "Download the VanGo App",
              style: TextStyle(
                fontSize: 36,
                fontWeight: FontWeight.bold,
                color: Colors.white,
                letterSpacing: 1.2,
              ),
              textAlign: TextAlign.center,
            )
                .animate(target: _isVisible ? 1 : 0)
                .fadeIn(duration: 600.ms)
                .slideY(begin: 0.3, curve: Curves.easeOut),

            const SizedBox(height: 20),

            // Subtitle
            const Text(
              "Book van rentals, manage cargo, and stay connected on the go.",
              style: TextStyle(
                fontSize: 18,
                color: Colors.white70,
                height: 1.8,
              ),
              textAlign: TextAlign.center,
            )
                .animate(target: _isVisible ? 1 : 0)
                .fadeIn(duration: 700.ms)
                .slideY(begin: 0.3, curve: Curves.easeOut),

            const SizedBox(height: 40),

            // Button with hover, pulse, glow
            MouseRegion(
              onEnter: (_) => setState(() => _isHovering = true),
              onExit: (_) => setState(() => _isHovering = false),
              child: Animate(
                onPlay: (controller) => controller.repeat(reverse: true),
                effects: [
                  ScaleEffect(
                    begin: const Offset(1, 1),
                    end: const Offset(1.05, 1.05),
                    duration: 1200.ms,
                    curve: Curves.easeInOut,
                  ),
                ],
                child: ElevatedButton(
                  onPressed: () {},
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.white,
                    foregroundColor: Colors.blue.shade700,
                    padding: const EdgeInsets.symmetric(
                        horizontal: 50, vertical: 20),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(50),
                    ),
                    elevation: _isHovering ? 16 : 10,
                    shadowColor: _isHovering
                        ? Colors.blueAccent.withOpacity(0.8)
                        : Colors.blueAccent.withOpacity(0.5),
                  ),
                  child: const Text(
                    "Download Now",
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                )
                    .animate(target: _isVisible ? 1 : 0)
                    .fadeIn(duration: 800.ms)
                    .slideY(begin: 0.2, curve: Curves.easeOut),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
