import 'package:flutter/material.dart';
import 'package:vangowebsite/screens/Dispatcher_Screen/dispatcher_dashboard_screen.dart';
import 'package:vangowebsite/screens/Driver_Screen/driver_dashboard_screen.dart';
import 'package:vangowebsite/screens/Owner_Screen/owner_dashboard_screen';
import 'package:vangowebsite/screens/Register_Screen/register_commuter_screen.dart';
import 'package:vangowebsite/screens/Register_Screen/register_dispatcher_screen.dart';
import 'package:vangowebsite/screens/Register_Screen/register_driver_screen.dart';
import 'screens/home_screen.dart';
import 'screens/login_screen.dart';
import 'screens/features_screen.dart';
import 'screens/contact_screen.dart';
import 'screens/Admin_Screen/admin_dashboard.dart'; // ✅ fixed import

void main() {
  runApp(const VangoWebsite());
}

class VangoWebsite extends StatelessWidget {
  const VangoWebsite({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'VanGo Website',
      theme: ThemeData(primarySwatch: Colors.blue),
      initialRoute: '/',
      routes: {
        '/': (context) => const HomeScreen(),
        '/login': (context) => const LoginScreen(),
        '/features': (context) => const FeaturesScreen(),
        '/contact': (context) => const ContactScreen(),
        '/admin': (context) => const AdminDashboard(), // ✅ dashboard route
      },
      /*home: const OwnerDashboard(
        terminalId: 1,
        terminalName: "Gensan Terminal",
        managerUsername: "Francis"), // Change this to test different screens */
    );
  }
}
