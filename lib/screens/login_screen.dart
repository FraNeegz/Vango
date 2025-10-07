import 'package:flutter/material.dart';
import 'package:vangowebsite/screens/Commuter_Screen/commuter_dashboard.dart';
import 'package:vangowebsite/service/register_service/register_van_driver_service.dart';
import 'package:vangowebsite/screens/Dispatcher_Screen/dispatcher_dashboard_screen.dart';
import 'package:vangowebsite/screens/Driver_Screen/driver_dashboard_screen.dart';
import 'package:vangowebsite/screens/Owner_Screen/owner_dashboard_screen';
import 'package:vangowebsite/screens/register_screen/register_commuter_screen.dart';
import 'package:vangowebsite/screens/Admin_Screen/admin_dashboard.dart';
import 'package:vangowebsite/screens/Manager_Screen/manager_dashboard.dart';
import '../service/auth_login_service.dart';

const Color colorEmerald = Color(0xFF1F7895);
const Color colorBlue = Color(0xFF1D84B5);

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final FocusNode _passwordFocus = FocusNode();

  bool _loading = false;
  bool _obscurePassword = true;
  String? _errorMessage;
  bool _rememberMe = false;

  Future<void> _handleLogin() async {
    setState(() {
      _loading = true;
      _errorMessage = null;
    });

    final email = _emailController.text.trim();
    final password = _passwordController.text.trim();

    if (email.isEmpty || password.isEmpty) {
      setState(() {
        _loading = false;
        _errorMessage = "Please enter both email and password.";
      });
      return;
    }

    try {
      final response = await AuthLoginService.login(email, password);

      setState(() => _loading = false);

      if (response['status'] == 'success') {
        final role = (response['role'] ?? '').toString();

        _emailController.clear();
        _passwordController.clear();

        if (!mounted) return;

        switch (role) {
  case 'Admin':
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (_) => const AdminDashboard()),
    );
    break;

  case 'Owner':
  Navigator.pushReplacement(
    context,
    MaterialPageRoute(
      builder: (_) => OwnerDashboard(
        terminalId: response['terminalId'] ?? 0,
        terminalName: response['terminalName'] ?? 'Unknown Terminal',
        managerUsername: response['username'] ?? '',
      ),
    ),
  );
  break;

  case 'Manager': // ✅ Manager has its own navigation
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (_) => const Placeholder(), // replace with ManagerDashboard later
      ),
    );
    break;

  case 'Dispatcher':
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (_) => const DispatcherDashboard()),
    );
    break;

  case 'Driver':
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (_) => const Placeholder()),
    );
    break;

  case 'Commuter':
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (_) => CommuterDashboard(commuterId: 0)),
    );
    break;

  default:
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('❓ Unknown role: $role')),
    );
}
      } else {
        setState(() => _errorMessage = response['message'] ?? "Invalid login");
      }
    } catch (e) {
      setState(() {
        _loading = false;
        _errorMessage = "Login failed: $e";
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final isWide = MediaQuery.of(context).size.width > 800;

    return Scaffold(
      body: Stack(
        children: [
          // Background gradient + illustration
          Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [colorEmerald, colorBlue],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
            ),
          ),

          // Abstract wave-like background
          Positioned(
            top: -100,
            left: -100,
            child: Container(
              width: 300,
              height: 300,
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.1),
                shape: BoxShape.circle,
              ),
            ),
          ),
          Positioned(
            bottom: -120,
            right: -120,
            child: Container(
              width: 350,
              height: 350,
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.08),
                shape: BoxShape.circle,
              ),
            ),
          ),

          // Main content
          isWide
              ? Row(
                  children: [
                    // Branding panel
                    Expanded(
                      child: Center(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: const [
                            Icon(Icons.directions_bus_filled,
                                size: 100, color: Colors.white),
                            SizedBox(height: 20),
                            Text(
                              "Welcome to VanGo",
                              style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 28,
                                  fontWeight: FontWeight.bold),
                            ),
                            SizedBox(height: 10),
                            Text(
                              "Smart Terminal & Dispatch Management",
                              style:
                                  TextStyle(color: Colors.white70, fontSize: 16),
                            ),
                          ],
                        ),
                      ),
                    ),

                    // Login card
                    Expanded(child: Center(child: _buildLoginCard())),
                  ],
                )
              : Center(child: _buildLoginCard()),
        ],
      ),
    );
  }

  Widget _buildLoginCard() {
    return Container(
      width: 400,
      padding: const EdgeInsets.all(32),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.15),
            blurRadius: 12,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Text("VanGo Login",
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
          const SizedBox(height: 24),

          TextField(
            controller: _emailController,
            textInputAction: TextInputAction.next,
            decoration: const InputDecoration(
              labelText: "Email",
              border: OutlineInputBorder(),
              prefixIcon: Icon(Icons.email_outlined),
            ),
          ),
          const SizedBox(height: 16),

          TextField(
            controller: _passwordController,
            obscureText: _obscurePassword,
            decoration: InputDecoration(
              labelText: "Password",
              border: const OutlineInputBorder(),
              prefixIcon: const Icon(Icons.lock_outline),
              suffixIcon: IconButton(
                icon: Icon(
                  _obscurePassword
                      ? Icons.visibility_off
                      : Icons.visibility,
                ),
                onPressed: () {
                  setState(() => _obscurePassword = !_obscurePassword);
                },
              ),
            ),
          ),
          const SizedBox(height: 12),

          Row(
            children: [
              Checkbox(
                value: _rememberMe,
                onChanged: (val) => setState(() => _rememberMe = val ?? false),
              ),
              const Text("Remember Me"),
              const Spacer(),
              TextButton(
                onPressed: () {},
                child: const Text("Forgot password?"),
              ),
            ],
          ),

          if (_errorMessage != null)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Text(_errorMessage!,
                  style: const TextStyle(color: Colors.red)),
            ),

          ElevatedButton(
            onPressed: _loading ? null : _handleLogin,
            style: ElevatedButton.styleFrom(
              padding: const EdgeInsets.symmetric(vertical: 14),
              backgroundColor: colorBlue,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(30),
              ),
            ),
            child: _loading
                ? const CircularProgressIndicator(color: Colors.white)
                : const Text("Log in",
                    style: TextStyle(fontSize: 16, color: Colors.white)),
          ),

          const SizedBox(height: 24),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Text("Don’t have an account? "),
              GestureDetector(
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                        builder: (_) => const RegisterCommuterScreen()),
                  );
                },
                child: const Text(
                  "Sign up here",
                  style: TextStyle(
                    color: colorEmerald,
                    fontWeight: FontWeight.bold,
                    decoration: TextDecoration.underline,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
