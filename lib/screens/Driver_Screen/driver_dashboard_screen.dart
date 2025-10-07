import 'package:flutter/material.dart';
import 'package:vangowebsite/screens/Driver_Screen/rental_request_screen.dart';
import 'package:vangowebsite/screens/Driver_Screen/view_cargo_screen.dart';
import 'package:vangowebsite/screens/Driver_Screen/view_schedule_screen.dart';
import 'package:vangowebsite/screens/Driver_Screen/view_screen_records_screen.dart';


// Color palette
const Color colorEmerald = Color(0xFF1F7895);
const Color colorBlue = Color(0xFF1D84B5);
const Color colorLightBlue = Color(0xFFE9F1F7);

class DriverDashboardScreen extends StatelessWidget {
  final String driverFullName;
  final String terminalName;

  const DriverDashboardScreen({
    super.key,
    required this.driverFullName,
    required this.terminalName,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: colorLightBlue,
      body: Row(
        children: [
          // ✅ Sidebar navigation
          Container(
            width: 260,
            color: colorEmerald,
            child: Column(
              children: [
                Container(
                  padding: const EdgeInsets.all(24),
                  alignment: Alignment.center,
                  child: Column(
                    children: [
                      const Icon(Icons.person, size: 80, color: Colors.white),
                      const SizedBox(height: 12),
                      Text(
                        driverFullName,
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        "Terminal: $terminalName",
                        style: const TextStyle(
                          color: Colors.white70,
                          fontSize: 14,
                        ),
                      ),
                    ],
                  ),
                ),
                const Divider(color: Colors.white54),
                _buildSidebarItem(
                  context,
                  "View Schedule",
                  Icons.schedule,
                  ViewScheduleScreen(terminalName: terminalName),
                ),
                _buildSidebarItem(
                  context,
                  "View Cargo",
                  Icons.local_shipping,
                  ViewCargoScreen(driverFullName: driverFullName),
                ),
                _buildSidebarItem(
                  context,
                  "Trip Records",
                  Icons.assignment,
                  ViewTripRecordsScreen(driverFullName: driverFullName),
                ),
                _buildSidebarItem(
                  context,
                  "Rental Request",
                  Icons.request_page,
                  const RentalRequestScreen(),
                ),
              ],
            ),
          ),

          // ✅ Main content area
          Expanded(
            child: Container(
              padding: const EdgeInsets.all(32),
              child: Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(Icons.dashboard, size: 100, color: colorBlue),
                    const SizedBox(height: 24),
                    Text(
                      "Welcome, $driverFullName",
                      style: const TextStyle(
                        fontSize: 32,
                        fontWeight: FontWeight.bold,
                        color: colorBlue,
                      ),
                    ),
                    const SizedBox(height: 12),
                    const Text(
                      "Select an option from the left menu to get started",
                      style: TextStyle(fontSize: 18, color: Colors.black54),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSidebarItem(BuildContext context, String title, IconData icon, Widget page) {
    return ListTile(
      leading: Icon(icon, color: Colors.white),
      title: Text(
        title,
        style: const TextStyle(color: Colors.white, fontSize: 16),
      ),
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(builder: (context) => page),
        );
      },
      hoverColor: Colors.white10,
    );
  }
}
