import 'package:flutter/material.dart';
import 'add_cargo_screen.dart';
import 'dispatch_van_screen.dart';
import 'manage_dispatch_screen.dart';
import 'queue_dispatch_screen.dart';
import 'view_cargo_records_screen.dart';
import 'view_dispatch_records_screen.dart';

const Color colorEmerald = Color(0xFF1F7895);
const Color colorBlue = Color(0xFF1D84B5);
const Color colorLightBlue = Color(0xFFE9F1F7);

class DispatcherDashboard extends StatelessWidget {
  const DispatcherDashboard({super.key});

  Widget _buildDashboardCard({
    required IconData icon,
    required String title,
    required VoidCallback onTap,
    required List<Color> colors,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: MouseRegion(
        cursor: SystemMouseCursors.click,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          curve: Curves.easeInOut,
          transform: Matrix4.identity()..scale(1.0),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: colors,
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(16),
            boxShadow: [
              BoxShadow(
                color: colors.last.withOpacity(0.4),
                blurRadius: 10,
                offset: const Offset(0, 6),
              ),
            ],
          ),
          child: Center(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(icon, size: 50, color: Colors.white),
                  const SizedBox(height: 14),
                  Text(
                    title,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    int crossAxisCount = 2;
    if (screenWidth > 1200) {
      crossAxisCount = 4;
    } else if (screenWidth > 800) {
      crossAxisCount = 3;
    }

    return Scaffold(
      backgroundColor: colorLightBlue,
      appBar: AppBar(
        title: const Text("Dispatcher Dashboard"),
        backgroundColor: colorEmerald,
        elevation: 0,
      ),
      body: Column(
        children: [
          // Profile Section
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(20),
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [colorEmerald, colorBlue],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
            ),
            child: Row(
              children: [
                const CircleAvatar(
                  radius: 30,
                  backgroundColor: Colors.white,
                  child: Icon(Icons.person, size: 36, color: colorEmerald),
                ),
                const SizedBox(width: 16),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: const [
                    Text(
                      "John Doe",
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                    Text(
                      "Dispatcher",
                      style: TextStyle(color: Colors.white70),
                    ),
                  ],
                ),
              ],
            ),
          ),

          // Summary widgets
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
            child: Row(
              children: [
                Expanded(
                  child: Card(
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    color: colorEmerald,
                    child: const Padding(
                      padding: EdgeInsets.all(16),
                      child: Text(
                        "Today: 5 Cargos",
                        style: TextStyle(
                          fontSize: 16,
                          color: Colors.white,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Card(
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    color: colorBlue,
                    child: const Padding(
                      padding: EdgeInsets.all(16),
                      child: Text(
                        "3 Vans Dispatched",
                        style: TextStyle(
                          fontSize: 16,
                          color: Colors.white,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),

          // Dashboard grid
          Expanded(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: GridView.count(
                crossAxisCount: crossAxisCount,
                crossAxisSpacing: 20,
                mainAxisSpacing: 20,
                children: [
                  _buildDashboardCard(
                    icon: Icons.inventory_2_outlined,
                    title: "Add Cargo",
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => const AddCargoScreen()),
                    ),
                    colors: [colorEmerald, colorBlue],
                  ),
                  _buildDashboardCard(
                    icon: Icons.local_shipping_outlined,
                    title: "Dispatch Van",
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => const DispatchVanScreen()),
                    ),
                    colors: [colorBlue, colorEmerald],
                  ),
                  _buildDashboardCard(
                    icon: Icons.calendar_today_outlined,
                    title: "Manage Dispatch",
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => const ManageDispatchScreen()),
                    ),
                    colors: [colorEmerald, colorEmerald],
                  ),
                  _buildDashboardCard(
                    icon: Icons.list_alt_outlined,
                    title: "Queue Dispatch",
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => const QueueDispatchScreen()),
                    ),
                    colors: [colorBlue, colorBlue],
                  ),
                  _buildDashboardCard(
                    icon: Icons.receipt_long_outlined,
                    title: "View Cargo Records",
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => const ViewCargoRecordsScreen()),
                    ),
                    colors: [colorEmerald, colorBlue],
                  ),
                  _buildDashboardCard(
                    icon: Icons.history_outlined,
                    title: "View Dispatch Records",
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => const ViewDispatchRecordsScreen()),
                    ),
                    colors: [colorBlue, colorEmerald],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
