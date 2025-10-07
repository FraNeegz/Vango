import 'package:flutter/material.dart';
import 'package:iconify_flutter/icons/mdi.dart';
import 'package:iconify_flutter/icons/fa6_solid.dart';
import 'feature_card.dart';

class FeatureGrid extends StatelessWidget {
  const FeatureGrid({super.key});

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.of(context).size.width;

    int crossAxisCount = 3;
    if (width < 600) {
      crossAxisCount = 1;
    } else if (width < 1000) {
      crossAxisCount = 2;
    }

    return Container(
      constraints: const BoxConstraints(maxWidth: 1200),
      padding: const EdgeInsets.all(24.0),
      child: Column(
        children: [
          const Text(
            "Apply as Terminal Partner",
            style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 12),
          const Text(
            "Get listed on VanGo’s app and offer services to thousands of commuters daily.",
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 16, color: Colors.black54),
          ),
          const SizedBox(height: 40),

          GridView.count(
            crossAxisCount: crossAxisCount,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            crossAxisSpacing: 24,
            mainAxisSpacing: 24,
            childAspectRatio: 1.1,
            children: const [
              FeatureCard(
                icon: Mdi.bus,
                title: "Van Rental on Available",
                subtitle: "View on Google Play",
                delay: 0,
              ),
              FeatureCard(
                icon: Mdi.calendar_clock,
                title: "Van Rentals & Baggage View",
                subtitle: "Easy schedule access",
                delay: 100,
              ),
              FeatureCard(
                icon: Mdi.package_variant,
                title: "Cargo & Baggage Services",
                subtitle: "Send & track deliveries",
                delay: 200,
              ),
              FeatureCard(
                icon: Fa6Solid.credit_card,
                title: "In-App Time Payments",
                subtitle: "Handled in system",
                delay: 300,
              ),
              FeatureCard(
                icon: Mdi.chat,
                title: "Peer & Chat",
                subtitle: "Connect with drivers",
                delay: 400,
              ),
              FeatureCard(
                icon: Mdi.star,
                title: "Ratings & Feedback",
                subtitle: "Review services",
                delay: 500,
              ),
            ],
          ),
        ],
      ),
    );
  }
}
