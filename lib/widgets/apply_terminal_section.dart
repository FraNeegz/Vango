import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:visibility_detector/visibility_detector.dart';
import 'package:vangowebsite/screens/Register_Screen/register_terminal_screen.dart';

class ApplyTerminalSection extends StatefulWidget {
  const ApplyTerminalSection({super.key});

  @override
  State<ApplyTerminalSection> createState() => _ApplyTerminalSectionState();
}

class _ApplyTerminalSectionState extends State<ApplyTerminalSection> {
  bool _isVisible = false;

  @override
  Widget build(BuildContext context) {
    final isMobile = MediaQuery.of(context).size.width < 800;

    return Container(
      padding: const EdgeInsets.symmetric(vertical: 80, horizontal: 32),
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [Color(0xFF1976D2), Color(0xFF64B5F6)],
          begin: Alignment.centerLeft,
          end: Alignment.centerRight,
        ),
      ),
      child: Center(
        child: Container(
          constraints: const BoxConstraints(maxWidth: 1100),
          padding: const EdgeInsets.all(40),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(20),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.15),
                blurRadius: 20,
                offset: const Offset(0, 10),
              ),
            ],
          ),
          child: VisibilityDetector(
            key: const Key("apply-terminal-section"),
            onVisibilityChanged: (info) {
              if (info.visibleFraction > 0.3 && !_isVisible) {
                setState(() => _isVisible = true);
              }
            },
            child: isMobile
                ? Column(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      _buildTextContent(isMobile)
                          .animate(target: _isVisible ? 1 : 0)
                          .fadeIn(duration: 600.ms)
                          .slideX(begin: -0.2, curve: Curves.easeOut),
                      const SizedBox(height: 20),
                      _buildImage()
                          .animate(target: _isVisible ? 1 : 0)
                          .fadeIn(duration: 600.ms)
                          .slideY(begin: 0.3, curve: Curves.easeOut),
                    ],
                  )
                : Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: _buildTextContent(isMobile)
                            .animate(target: _isVisible ? 1 : 0)
                            .fadeIn(duration: 600.ms)
                            .slideX(begin: -0.2, curve: Curves.easeOut),
                      ),
                      const SizedBox(width: 40),
                      Expanded(
                        child: _buildImage()
                            .animate(target: _isVisible ? 1 : 0)
                            .fadeIn(duration: 600.ms)
                            .slideX(begin: 0.3, curve: Curves.easeOut),
                      ),
                    ],
                  ),
          ),
        ),
      ),
    );
  }

  /// Text Section
  Widget _buildTextContent(bool isMobile) {
    return Column(
      crossAxisAlignment:
          isMobile ? CrossAxisAlignment.center : CrossAxisAlignment.start,
      children: [
        const Text(
          "Apply as Terminal Partner",
          style: TextStyle(
            fontSize: 28,
            fontWeight: FontWeight.bold,
            color: Colors.black87,
          ),
        ),
        const SizedBox(height: 12),
        const Text(
          "Get listed on VanGo’s app and offer services to thousands of commuters daily.",
          style: TextStyle(fontSize: 16, color: Colors.black54, height: 1.5),
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 24),
        Wrap(
          spacing: 16,
          runSpacing: 10,
          alignment: isMobile ? WrapAlignment.center : WrapAlignment.start,
          children: [
            ElevatedButton(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const RegisterTerminalWebPage(),
                  ),
                );
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.blue,
                padding:
                    const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(30),
                ),
              ),
              child: const Text(
                "Apply Now",
                style: TextStyle(fontSize: 16, color: Colors.white),
              ),
            ),
            OutlinedButton(
              onPressed: () {},
              style: OutlinedButton.styleFrom(
                side: const BorderSide(color: Colors.blue, width: 1.5),
                padding:
                    const EdgeInsets.symmetric(horizontal: 28, vertical: 14),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(30),
                ),
              ),
              child: const Text(
                "Learn More",
                style: TextStyle(fontSize: 16, color: Colors.blue),
              ),
            ),
          ],
        ),
      ],
    );
  }

  /// Animated Van Image
  Widget _buildImage() {
    return Center(
      child: Image.asset(
        "assets/images/van.png",
        height: 200,
        fit: BoxFit.contain,
      )
          // Idle floating effect
          .animate(onPlay: (controller) => controller.repeat(reverse: true))
          .moveY(begin: -10, end: 10, duration: 2500.ms, curve: Curves.easeInOut),
    );
  }
}
