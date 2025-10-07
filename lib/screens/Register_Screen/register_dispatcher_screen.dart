import 'package:flutter/material.dart';

class RegisterDispatcherScreen extends StatefulWidget {
  const RegisterDispatcherScreen({super.key});

  @override
  State<RegisterDispatcherScreen> createState() =>
      _RegisterDispatcherScreenState();
}

class _RegisterDispatcherScreenState extends State<RegisterDispatcherScreen> {
  final _formKey = GlobalKey<FormState>();

  final TextEditingController _usernameController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final TextEditingController _firstnameController = TextEditingController();
  final TextEditingController _middlenameController = TextEditingController();
  final TextEditingController _lastnameController = TextEditingController();
  final TextEditingController _birthdateController = TextEditingController();
  final TextEditingController _addressController = TextEditingController();
  final TextEditingController _contactNumberController =
      TextEditingController();
  final TextEditingController _emailController = TextEditingController();

  bool _loading = false;
  bool _obscurePassword = true;

  Future<void> _pickBirthdate() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: DateTime(now.year - 20),
      firstDate: DateTime(1900),
      lastDate: now,
    );

    if (picked != null) {
      setState(() {
        _birthdateController.text =
            "${picked.year}-${picked.month.toString().padLeft(2, '0')}-${picked.day.toString().padLeft(2, '0')}";
      });
    }
  }

  Future<void> _handleRegisterDispatcher() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _loading = true);

    await Future.delayed(const Duration(seconds: 2)); // simulate API call

    setState(() => _loading = false);

    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text("✅ Dispatcher registered successfully!")),
    );
  }

  InputDecoration _inputDecoration(String label, IconData icon) {
    return InputDecoration(
      labelText: label,
      prefixIcon: Icon(icon),
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
      contentPadding: const EdgeInsets.symmetric(vertical: 18, horizontal: 12),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: const BorderSide(color: Colors.blue, width: 2),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final cardWidth = screenWidth < 800 ? (screenWidth * 0.95) : 900.0;

    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            colors: [
              const Color(0xFF1F7895),
              const Color(0xFF1D84B5),
              Colors.blue.shade50,
            ],
          ),
        ),
        child: Center(
          child: Container(
            width: cardWidth,
            padding: const EdgeInsets.all(32),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.1),
                  blurRadius: 12,
                  offset: const Offset(0, 5),
                ),
              ],
            ),
            child: Form(
              key: _formKey,
              child: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const Text(
                      "Dispatcher Registration",
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 30),

                    // Two-column layout
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Left column
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text("Account Information",
                                  style: TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.bold)),
                              const SizedBox(height: 12),

                              // Username
                              TextFormField(
                                controller: _usernameController,
                                decoration: _inputDecoration(
                                    "Username", Icons.person_outline),
                                validator: (value) =>
                                    value == null || value.isEmpty
                                        ? "Enter username"
                                        : null,
                              ),
                              const SizedBox(height: 16),

                              // Password
                              TextFormField(
                                controller: _passwordController,
                                obscureText: _obscurePassword,
                                decoration: _inputDecoration(
                                    "Password", Icons.lock_outline).copyWith(
                                  suffixIcon: IconButton(
                                    icon: Icon(_obscurePassword
                                        ? Icons.visibility_off
                                        : Icons.visibility),
                                    onPressed: () {
                                      setState(() => _obscurePassword =
                                          !_obscurePassword);
                                    },
                                  ),
                                ),
                                validator: (value) => value == null ||
                                        value.isEmpty
                                    ? "Enter password"
                                    : null,
                              ),
                              const SizedBox(height: 16),

                              // Email
                              TextFormField(
                                controller: _emailController,
                                keyboardType: TextInputType.emailAddress,
                                decoration: _inputDecoration(
                                    "Email", Icons.email_outlined),
                                validator: (value) =>
                                    value == null || value.isEmpty
                                        ? "Enter email"
                                        : null,
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 24),

                        // Right column
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text("Personal Information",
                                  style: TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.bold)),
                              const SizedBox(height: 12),

                              // First Name
                              TextFormField(
                                controller: _firstnameController,
                                decoration: _inputDecoration(
                                    "First Name", Icons.badge_outlined),
                                validator: (value) =>
                                    value == null || value.isEmpty
                                        ? "Enter first name"
                                        : null,
                              ),
                              const SizedBox(height: 16),

                              // Middle Name
                              TextFormField(
                                controller: _middlenameController,
                                decoration: _inputDecoration(
                                    "Middle Name", Icons.badge_outlined),
                              ),
                              const SizedBox(height: 16),

                              // Last Name
                              TextFormField(
                                controller: _lastnameController,
                                decoration: _inputDecoration(
                                    "Last Name", Icons.badge_outlined),
                                validator: (value) =>
                                    value == null || value.isEmpty
                                        ? "Enter last name"
                                        : null,
                              ),
                              const SizedBox(height: 16),

                              // Birthdate
                              TextFormField(
                                controller: _birthdateController,
                                readOnly: true,
                                onTap: _pickBirthdate,
                                decoration: _inputDecoration(
                                    "Birthdate", Icons.calendar_today_outlined),
                                validator: (value) =>
                                    value == null || value.isEmpty
                                        ? "Select birthdate"
                                        : null,
                              ),
                              const SizedBox(height: 16),

                              // Address
                              TextFormField(
                                controller: _addressController,
                                decoration: _inputDecoration(
                                    "Address", Icons.home_outlined),
                                validator: (value) =>
                                    value == null || value.isEmpty
                                        ? "Enter address"
                                        : null,
                              ),
                              const SizedBox(height: 16),

                              // Contact Number
                              TextFormField(
                                controller: _contactNumberController,
                                keyboardType: TextInputType.phone,
                                decoration: _inputDecoration(
                                    "Contact Number", Icons.phone_outlined),
                                validator: (value) => value == null ||
                                        value.isEmpty
                                    ? "Enter contact number"
                                    : null,
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 30),

                    // Register button
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed:
                            _loading ? null : _handleRegisterDispatcher,
                        style: ElevatedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(30),
                          ),
                          elevation: 5,
                          backgroundColor: Colors.blue,
                          shadowColor: Colors.blueAccent.withOpacity(0.5),
                        ),
                        child: _loading
                            ? const CircularProgressIndicator(
                                color: Colors.white)
                            : const Text(
                                "Register Dispatcher",
                                style: TextStyle(
                                    fontSize: 18, color: Colors.white),
                              ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
