import 'package:flutter/material.dart';
import '../widgets/feature_card.dart';
import '../widgets/footer_section.dart'; // make sure footer exists

class FeaturesScreen extends StatelessWidget {
  const FeaturesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        width: double.infinity,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Colors.white, Color(0xFFE9F1F7)], // white → light blue
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(32),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              const SizedBox(height: 40),

              // Header
              const Text(
                "✨ VanGo Features",
                style: TextStyle(fontSize: 30, fontWeight: FontWeight.bold),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 12),
              const Text(
                "Everything you need for a smarter van travel experience",
                style: TextStyle(fontSize: 16, color: Colors.black54),
                textAlign: TextAlign.center,
              ),

              const SizedBox(height: 32),

              // Features Grid (2 per row layout with Wrap)
              Wrap(
                spacing: 20,
                runSpacing: 20,
                alignment: WrapAlignment.center,
                children: const [
                  FeatureCard(
                    icon: "mdi:calendar-clock",
                    title: "Smart Booking",
                    description:
                        "Book van trips in advance or on-demand. See available schedules and secure your seat with just a few taps.",
                  ),
                  FeatureCard(
                    icon: "mdi:package-variant-closed",
                    title: "Cargo & Baggage Services",
                    description:
                        "Easily send cargo and baggage with digital tracking and receipts.",
                  ),
                  FeatureCard(
                    icon: "mdi:credit-card",
                    title: "In-App & Flexible Payments",
                    description:
                        "Pay securely using GCash, PayMaya, or cash at terminals—giving commuters more flexibility.",
                  ),
                  FeatureCard(
                    icon: "mdi:update",
                    title: "Real-Time Updates",
                    description:
                        "Stay informed with real-time van schedules, trip statuses, and cargo delivery progress.",
                  ),
                  FeatureCard(
                    icon: "mdi:chat",
                    title: "In-App Chat",
                    description:
                        "Directly communicate with drivers or terminal staff for rental inquiries or cargo updates.",
                  ),
                  FeatureCard(
                    icon: "mdi:star",
                    title: "Ratings & Feedback",
                    description:
                        "Rate terminals and services to help improve commuter experience and encourage reliability.",
                  ),
                ],
              ),

              const SizedBox(height: 40),

              // CTA button
              ElevatedButton(
                onPressed: () {
                  // TODO: navigate to booking or home
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.blue.shade700,
                  padding:
                      const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
                child: const Text(
                  "🚐 Book Your First Trip",
                  style: TextStyle(fontSize: 16, color: Colors.white),
                ),
              ),

              const SizedBox(height: 40),

              // Footer
              const FooterSection(),
            ],
          ),
        ),
      ),
    );
  }
}
