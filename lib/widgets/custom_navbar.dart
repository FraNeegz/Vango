import 'package:flutter/material.dart';
import 'package:iconify_flutter/iconify_flutter.dart';
import 'package:iconify_flutter/icons/mdi.dart';

class CustomNavbar extends StatelessWidget {
  final String currentRoute; // 👈 highlight active page

  const CustomNavbar({super.key, required this.currentRoute});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 8,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          // ✅ Logo
          Row(
            children: const [
              Iconify(Mdi.bus, color: Colors.blue, size: 32),
              SizedBox(width: 8),
              Text(
                "VanGo",
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: Colors.black87,
                  letterSpacing: 1,
                ),
              ),
            ],
          ),

          // ✅ Nav Items
          Row(
            children: [
              _NavItem(icon: Mdi.home, label: "Home", route: '/', currentRoute: currentRoute),
              _NavItem(icon: Mdi.star, label: "Features", route: '/features', currentRoute: currentRoute),
              _NavItem(icon: Mdi.phone, label: "Contact", route: '/contact', currentRoute: currentRoute),
              _NavItem(icon: Mdi.information, label: "Login", route: '/login', currentRoute: currentRoute),
            ],
          ),
        ],
      ),
    );
  }
}

class _NavItem extends StatefulWidget {
  final String icon;
  final String label;
  final String route;
  final String currentRoute;

  const _NavItem({
    required this.icon,
    required this.label,
    required this.route,
    required this.currentRoute,
    super.key,
  });

  @override
  State<_NavItem> createState() => _NavItemState();
}

class _NavItemState extends State<_NavItem> {
  bool _isHovering = false;

  @override
  Widget build(BuildContext context) {
    final bool isActive = widget.route == widget.currentRoute;

    return MouseRegion(
      onEnter: (_) => setState(() => _isHovering = true),
      onExit: (_) => setState(() => _isHovering = false),
      child: GestureDetector(
        onTap: () => Navigator.pushNamed(context, widget.route),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                children: [
                  Iconify(
                    widget.icon,
                    size: 20,
                    color: isActive || _isHovering ? Colors.blue : Colors.black87,
                  ),
                  const SizedBox(width: 6),
                  Text(
                    widget.label,
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: isActive || _isHovering ? FontWeight.bold : FontWeight.normal,
                      color: isActive || _isHovering ? Colors.blue : Colors.black87,
                    ),
                  ),
                ],
              ),
              // ✅ Underline effect
              AnimatedContainer(
                duration: const Duration(milliseconds: 250),
                margin: const EdgeInsets.only(top: 4),
                height: 2,
                width: (isActive || _isHovering) ? 20 : 0,
                color: Colors.blue,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
