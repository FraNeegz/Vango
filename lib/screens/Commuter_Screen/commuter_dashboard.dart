import 'package:flutter/material.dart';
import 'package:vangowebsite/screens/Commuter_Screen/register_driver_van_screen.dart';


const Color colorEmerald = Color(0xFF1F7895);
const Color colorBlue = Color(0xFF1D84B5);
const Color colorLightBlue = Color(0xFFE9F1F7);

class CommuterDashboard extends StatelessWidget {
  final int commuterId;
  const CommuterDashboard({super.key, required this.commuterId});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: colorLightBlue,
      appBar: AppBar(
        backgroundColor: colorBlue,
        elevation: 0,
        title: const Text("Commuter Dashboard"),
        actions: [
          CircleAvatar(
            backgroundImage: const AssetImage("assets/images/vango.png"),
            radius: 18,
            child: Text(
              commuterId.toString(),
              style: const TextStyle(fontSize: 10, color: Colors.white),
            ),
          ),
          const SizedBox(width: 16),
        ],
      ),
      body: Center(
        child: Container(
          constraints: const BoxConstraints(maxWidth: 1000),
          padding: const EdgeInsets.all(24),
          child: GridView.count(
            crossAxisCount: MediaQuery.of(context).size.width > 800 ? 3 : 2,
            crossAxisSpacing: 20,
            mainAxisSpacing: 20,
            children: [
              _buildMenuCard(
                context,
                title: "View Trip Schedule",
                icon: Icons.schedule,
                page: const TripScheduleScreen(),
              ),
              _buildMenuCard(
                context,
                title: "View Cargo Record",
                icon: Icons.local_shipping,
                page: const CargoRecordScreen(),
              ),
              _buildMenuCard(
                context,
                title: "Apply Membership",
                icon: Icons.card_membership,
                page: const RegisterDriverAndVanScreen(), // ✅ linked
              ),
              _buildMenuCard(
                context,
                title: "Request Van Rental",
                icon: Icons.directions_bus,
                page: const VanRentalScreen(),
              ),
              _buildMenuCard(
                context,
                title: "View Fares",
                icon: Icons.attach_money,
                page: const FaresScreen(),
              ),
              _buildMenuCard(
                context,
                title: "Gcash Payment",
                icon: Icons.account_balance_wallet,
                page: const GcashPaymentScreen(),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildMenuCard(
      BuildContext context, {
        required String title,
        required IconData icon,
        required Widget page,
      }) {
    return InkWell(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => page),
        );
      },
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          boxShadow: const [
            BoxShadow(
              color: Colors.black12,
              blurRadius: 6,
              offset: Offset(0, 3),
            ),
          ],
        ),
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 50, color: colorBlue),
            const SizedBox(height: 12),
            Text(
              title,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: colorEmerald,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// 🚀 Placeholder pages (replace with real ones later)
class TripScheduleScreen extends StatelessWidget {
  const TripScheduleScreen({super.key});
  @override
  Widget build(BuildContext context) {
    return _buildScaffold("Trip Schedule");
  }
}

class CargoRecordScreen extends StatelessWidget {
  const CargoRecordScreen({super.key});
  @override
  Widget build(BuildContext context) {
    return _buildScaffold("Cargo Record");
  }
}

class VanRentalScreen extends StatelessWidget {
  const VanRentalScreen({super.key});
  @override
  Widget build(BuildContext context) {
    return _buildScaffold("Van Rental");
  }
}

class FaresScreen extends StatelessWidget {
  const FaresScreen({super.key});
  @override
  Widget build(BuildContext context) {
    return _buildScaffold("Fares");
  }
}

class GcashPaymentScreen extends StatelessWidget {
  const GcashPaymentScreen({super.key});
  @override
  Widget build(BuildContext context) {
    return _buildScaffold("Gcash Payment");
  }
}

// 🔹 Shared scaffold builder for placeholders
Widget _buildScaffold(String title) {
  return Scaffold(
    appBar: AppBar(title: Text(title), backgroundColor: colorBlue),
    body: Center(
      child: Text(
        "This is the $title screen",
        style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w500),
      ),
    ),
  );
}
