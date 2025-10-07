import 'package:flutter/material.dart';
import '../theme/app_colors.dart';

class HeroSection extends StatelessWidget {
  final VoidCallback? onScrollDown;
  const HeroSection({super.key, this.onScrollDown});

  @override
  Widget build(BuildContext context) {
    final isWide = MediaQuery.of(context).size.width > 900;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 80, horizontal: 32),
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [AppColors.primaryBlue, AppColors.secondaryBlue],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: Stack(
        alignment: Alignment.center,
        children: [
          // Main content
          Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              isWide
                  ? Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(child: _buildTextContent(isWide)),
                        const SizedBox(width: 40),
                        Expanded(
                          child: Image.asset(
                            "assets/images/van.png",
                            height: 450,
                            fit: BoxFit.contain,
                          ),
                        ),
                      ],
                    )
                  : Column(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        _buildTextContent(isWide),
                        const SizedBox(height: 30),
                        Image.asset(
                          "assets/images/van.png",
                          height: 300,
                          fit: BoxFit.contain,
                        ),
                      ],
                    ),
              const SizedBox(height: 60),
            ],
          ),

          // 🔽 Scroll-down indicator
          Positioned(
            bottom: 10,
            child: _ScrollDownIndicator(onTap: onScrollDown),
          ),
        ],
      ),
    );
  }

  Widget _buildTextContent(bool isWide) {
    return Column(
      crossAxisAlignment:
          isWide ? CrossAxisAlignment.start : CrossAxisAlignment.center,
      children: [
        const Text(
          "Van Rentals & Cargo\nMade Easy",
          style: TextStyle(
            fontSize: 46,
            fontWeight: FontWeight.bold,
            color: Colors.white,
            height: 1.2,
          ),
          textAlign: TextAlign.start,
        ),
        const SizedBox(height: 20),
        const Text(
          "Easier and more affordable van booking & cargo delivery.\n"
          "Apply as a terminal partner today!",
          style: TextStyle(fontSize: 18, color: Colors.white70),
          textAlign: TextAlign.start,
        ),
        const SizedBox(height: 30),

        Row(
          mainAxisAlignment:
              isWide ? MainAxisAlignment.start : MainAxisAlignment.center,
          children: [
            ElevatedButton(
              onPressed: () {},
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.white,
                foregroundColor: AppColors.primaryBlue,
                padding:
                    const EdgeInsets.symmetric(horizontal: 36, vertical: 18),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(50),
                ),
                elevation: 3,
              ),
              child: const Text(
                "Book Now",
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
            ),
            const SizedBox(width: 16),
            OutlinedButton(
              onPressed: () {},
              style: OutlinedButton.styleFrom(
                side: const BorderSide(color: Colors.white, width: 2),
                padding:
                    const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(50),
                ),
              ),
              child: const Text(
                "Learn More",
                style: TextStyle(color: Colors.white, fontSize: 16),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

/// 🔽 Custom bouncing scroll indicator with click support
class _ScrollDownIndicator extends StatefulWidget {
  final VoidCallback? onTap;
  const _ScrollDownIndicator({this.onTap});

  @override
  State<_ScrollDownIndicator> createState() => _ScrollDownIndicatorState();
}

class _ScrollDownIndicatorState extends State<_ScrollDownIndicator>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _animation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1000),
    )..repeat(reverse: true);

    _animation = Tween<double>(begin: 0, end: 12).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: widget.onTap,
      child: AnimatedBuilder(
        animation: _animation,
        builder: (context, child) {
          return Transform.translate(
            offset: Offset(0, _animation.value),
            child: child,
          );
        },
        child: const Icon(
          Icons.keyboard_arrow_down_rounded,
          size: 40,
          color: Colors.white,
        ),
      ),
    );
  }
}
