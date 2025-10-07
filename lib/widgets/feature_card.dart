import 'package:flutter/material.dart';
import 'package:iconify_flutter/iconify_flutter.dart';
import 'package:visibility_detector/visibility_detector.dart';

class FeatureCard extends StatefulWidget {
  final String icon;
  final String title;
  final String? description;
  final String? subtitle;
  final int delay; // ⏳ animation delay in milliseconds

  const FeatureCard({
    super.key,
    required this.icon,
    required this.title,
    this.description,
    this.subtitle,
    this.delay = 0,
  });

  @override
  State<FeatureCard> createState() => _FeatureCardState();
}

class _FeatureCardState extends State<FeatureCard>
    with TickerProviderStateMixin {
  bool _hovering = false;
  bool _visible = false;

  late AnimationController _fadeController;
  late Animation<double> _fade;
  late Animation<Offset> _slide;

  late AnimationController _floatController;
  late Animation<double> _float;
  late Animation<double> _glow;

  @override
  void initState() {
    super.initState();

    // ✅ Fade + Slide animation for entry
    _fadeController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    );
    _fade = CurvedAnimation(parent: _fadeController, curve: Curves.easeOut);
    _slide = Tween<Offset>(
      begin: const Offset(0, 0.1),
      end: Offset.zero,
    ).animate(CurvedAnimation(parent: _fadeController, curve: Curves.easeOut));

    // ✅ Floating + Glowing animation for icon
    _floatController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2000),
    )..repeat(reverse: true);

    _float = Tween<double>(begin: 0, end: -6).animate(
      CurvedAnimation(parent: _floatController, curve: Curves.easeInOut),
    );

    _glow = Tween<double>(begin: 0.2, end: 0.6).animate(
      CurvedAnimation(parent: _floatController, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _fadeController.dispose();
    _floatController.dispose();
    super.dispose();
  }

  void _triggerAnimation() async {
    if (!_visible) {
      setState(() => _visible = true);
      await Future.delayed(Duration(milliseconds: widget.delay));
      if (mounted) _fadeController.forward();
    }
  }

  @override
  Widget build(BuildContext context) {
    final isWide = MediaQuery.of(context).size.width > 600;

    return VisibilityDetector(
      key: Key(widget.title),
      onVisibilityChanged: (info) {
        if (info.visibleFraction > 0.2) {
          _triggerAnimation();
        }
      },
      child: FadeTransition(
        opacity: _fade,
        child: SlideTransition(
          position: _slide,
          child: MouseRegion(
            onEnter: (_) => setState(() => _hovering = true),
            onExit: (_) => setState(() => _hovering = false),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              transform: _hovering
                  ? (Matrix4.identity()..scale(1.02))
                  : Matrix4.identity(),
              curve: Curves.easeInOut,
              margin: const EdgeInsets.all(8),
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
                boxShadow: [
                  BoxShadow(
                    color: _hovering
                        ? Colors.black.withOpacity(0.15)
                        : Colors.black.withOpacity(0.08),
                    blurRadius: _hovering ? 12 : 8,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: isWide
                  ? Row(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: _buildContent(),
                    )
                  : Column(
                      mainAxisSize: MainAxisSize.min,
                      children: _buildContent(),
                    ),
            ),
          ),
        ),
      ),
    );
  }

  List<Widget> _buildContent() {
    return [
      // Icon box with floating + glowing effect
      AnimatedBuilder(
        animation: Listenable.merge([_float, _glow]),
        builder: (context, child) {
          // Increase glow intensity if hovering
          final glowValue = _hovering ? (_glow.value + 0.3).clamp(0.0, 1.0) : _glow.value;

          return Transform.translate(
            offset: Offset(0, _float.value),
            child: Container(
              width: 60,
              height: 60,
              margin: const EdgeInsets.only(bottom: 12, right: 16),
              decoration: BoxDecoration(
                color: Colors.blue.shade50,
                borderRadius: BorderRadius.circular(12),
                boxShadow: [
                  BoxShadow(
                    color: Colors.blue.withOpacity(glowValue),
                    blurRadius: 14,
                    spreadRadius: 2,
                  ),
                ],
              ),
              child: Center(
                child: Iconify(
                  widget.icon,
                  size: 32,
                  color: Colors.blue.shade700,
                ),
              ),
            ),
          );
        },
      ),

      // Texts
      Expanded(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              widget.title,
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            if (widget.description != null) ...[
              const SizedBox(height: 6),
              Text(
                widget.description!,
                style: const TextStyle(
                  fontSize: 14,
                  color: Colors.black87,
                ),
              ),
            ],
            if (widget.subtitle != null) ...[
              const SizedBox(height: 6),
              Text(
                widget.subtitle!,
                style: const TextStyle(
                  fontSize: 13,
                  color: Colors.black54,
                ),
              ),
            ],
          ],
        ),
      ),
    ];
  }
}
