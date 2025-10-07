import 'package:flutter/material.dart';
import 'package:iconify_flutter/iconify_flutter.dart';
import 'package:iconify_flutter/icons/fa6_brands.dart'; // Social media icons

class FooterSection extends StatelessWidget {
  const FooterSection({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      color: Colors.blueGrey[900],
      padding: const EdgeInsets.symmetric(vertical: 40, horizontal: 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Top Columns (Links)
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: const [
              _FooterColumn(
                title: "LANGUAGE & REGION",
                items: ["Philippines", "English"],
              ),
              _FooterColumn(
                title: "SERVICES",
                items: [
                  "Van Rentals",
                  "Cargo & Baggage",
                  "Schedule View",
                  "Flexible Payments",
                ],
              ),
              _FooterColumn(
                title: "SUPPORT",
                items: [
                  "Customer Support",
                  "Partner Support",
                  "Find a Terminal",
                  "Contact Us"
                ],
              ),
              _FooterColumn(
                title: "COMPANY",
                items: [
                  "About VanGo",
                  "Case Studies",
                  "Industries",
                  "Careers",
                  "Drive for Us",
                  "Legal & Privacy",
                ],
              ),
            ],
          ),
          const SizedBox(height: 40),

          // Social Row
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                "FOLLOW VANGO",
                style: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 16),
              Row(
                children: const [
                  _SocialIcon(icon: Fa6Brands.facebook_f, label: "Facebook"),
                  SizedBox(width: 16),
                  _SocialIcon(icon: Fa6Brands.instagram, label: "Instagram"),
                  SizedBox(width: 16),
                  _SocialIcon(icon: Fa6Brands.linkedin_in, label: "LinkedIn"),
                  SizedBox(width: 16),
                  _SocialIcon(icon: Fa6Brands.tiktok, label: "TikTok"),
                ],
              ),
            ],
          ),
          const SizedBox(height: 30),

          // Divider
          Divider(color: Colors.white.withValues(alpha: 0.3)),

          // Contact & Logo Row
          Padding(
            padding: const EdgeInsets.only(top: 16),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: const [
                    Icon(Icons.support_agent, color: Colors.white, size: 18),
                    SizedBox(width: 8),
                    Text("Customer Support",
                        style: TextStyle(color: Colors.white70)),
                    SizedBox(width: 24),
                    Icon(Icons.email, color: Colors.white, size: 18),
                    SizedBox(width: 8),
                    Text("Partner Inquiries",
                        style: TextStyle(color: Colors.white70)),
                  ],
                ),
                const Text(
                  "VanGoApp",
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _FooterColumn extends StatelessWidget {
  final String title;
  final List<String> items;

  const _FooterColumn({required this.title, required this.items});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Padding(
        padding: const EdgeInsets.all(8.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: const TextStyle(
                color: Colors.blueAccent,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 12),
            for (var item in items)
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Text(
                  item,
                  style: const TextStyle(color: Colors.white70, fontSize: 14),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _SocialIcon extends StatelessWidget {
  final String icon;
  final String label;

  const _SocialIcon({required this.icon, required this.label});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Iconify(icon, color: Colors.white, size: 28),
        const SizedBox(height: 4),
        Text(label, style: const TextStyle(color: Colors.white70, fontSize: 12)),
      ],
    );
  }
}
