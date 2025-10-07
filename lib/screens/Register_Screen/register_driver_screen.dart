import 'package:flutter/material.dart';

class RegisterDriverScreen extends StatefulWidget {
  const RegisterDriverScreen({super.key});

  @override
  State<RegisterDriverScreen> createState() => _RegisterDriverScreenState();
}

class _RegisterDriverScreenState extends State<RegisterDriverScreen> {
  final _formKey = GlobalKey<FormState>();

  final TextEditingController _firstnameController = TextEditingController();
  final TextEditingController _middlenameController = TextEditingController();
  final TextEditingController _lastnameController = TextEditingController();
  final TextEditingController _birthdateController = TextEditingController();
  final TextEditingController _addressController = TextEditingController();
  final TextEditingController _contactNumberController = TextEditingController();
  final TextEditingController _licenseNumberController = TextEditingController();

  bool _loading = false;

  Future<void> _pickBirthdate() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: DateTime(now.year - 20), // default: 20 years old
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

  Future<void> _handleApplicationSubmit() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _loading = true);

    // TODO: Call your API service here
    await Future.delayed(const Duration(seconds: 2)); // simulate API call

    setState(() => _loading = false);

    if (!mounted) return;
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text("Application Submitted"),
        content: const Text(
          "✅ Thank you for applying as a driver with VanGo!\n\n"
          "Our team will review your application and contact you if you are shortlisted.",
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("OK"),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final cardWidth = screenWidth < 600 ? (screenWidth * 0.95) : 700.0;
    final isMobile = screenWidth < 600;

    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            colors: [
              const Color(0xFF1F7895), // Emerald
              const Color(0xFF1D84B5), // Blue
              Colors.blue.shade50, // Light background
            ],
          ),
        ),
        child: Center(
          child: Container(
            width: cardWidth,
            padding: const EdgeInsets.all(32),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.1),
                  blurRadius: 10,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Form(
              key: _formKey,
              child: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // Title + Subtitle
                    Column(
                      children: [
                        Icon(
                          Icons.drive_eta,
                          size: 52,
                          color: Colors.blue.shade700,
                        ),
                        const SizedBox(height: 12),
                        const Text(
                          "Driver Application Form",
                          style: TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 6),
                        const Text(
                          "Please complete the form below to apply as a driver with VanGo.",
                          textAlign: TextAlign.center,
                          style: TextStyle(color: Colors.black54),
                        ),
                        const SizedBox(height: 24),
                      ],
                    ),

                    // PERSONAL DETAILS
                    Text("Personal Details",
                        style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: Colors.blue.shade700)),
                    const SizedBox(height: 12),

                    isMobile
                        ? Column(
                            children: [
                              _buildTextField("First Name", _firstnameController,
                                  Icons.badge_outlined, true),
                              const SizedBox(height: 16),
                              _buildTextField("Middle Name",
                                  _middlenameController, Icons.badge_outlined),
                              const SizedBox(height: 16),
                              _buildTextField("Last Name", _lastnameController,
                                  Icons.badge_outlined, true),
                              const SizedBox(height: 16),
                            ],
                          )
                        : Row(
                            children: [
                              Expanded(
                                child: _buildTextField("First Name",
                                    _firstnameController, Icons.badge_outlined, true),
                              ),
                              const SizedBox(width: 16),
                              Expanded(
                                child: _buildTextField("Middle Name",
                                    _middlenameController, Icons.badge_outlined),
                              ),
                              const SizedBox(width: 16),
                              Expanded(
                                child: _buildTextField("Last Name",
                                    _lastnameController, Icons.badge_outlined, true),
                              ),
                            ],
                          ),

                    const SizedBox(height: 16),

                    TextFormField(
                      controller: _birthdateController,
                      readOnly: true,
                      onTap: _pickBirthdate,
                      decoration: const InputDecoration(
                        labelText: "Birthdate",
                        prefixIcon: Icon(Icons.calendar_today_outlined),
                        border: OutlineInputBorder(),
                      ),
                      validator: (value) =>
                          value == null || value.isEmpty ? "Select birthdate" : null,
                    ),
                    const SizedBox(height: 24),

                    // CONTACT DETAILS
                    Text("Contact Details",
                        style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: Colors.blue.shade700)),
                    const SizedBox(height: 12),

                    _buildTextField(
                        "Address", _addressController, Icons.home_outlined, true),
                    const SizedBox(height: 16),

                    _buildTextField("Contact Number", _contactNumberController,
                        Icons.phone_outlined, true, true),
                    const SizedBox(height: 24),

                    // DRIVER CREDENTIALS
                    Text("Driver Credentials",
                        style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: Colors.blue.shade700)),
                    const SizedBox(height: 12),

                    _buildTextField("License Number", _licenseNumberController,
                        Icons.credit_card_outlined, true),
                    const SizedBox(height: 28),

                    // Submit button
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: _loading ? null : _handleApplicationSubmit,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.blue.shade700,
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8),
                          ),
                        ),
                        child: _loading
                            ? const CircularProgressIndicator(color: Colors.white)
                            : const Text(
                                "Submit Application",
                                style: TextStyle(
                                    fontSize: 16, color: Colors.white),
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

  // Helper function for form fields
  Widget _buildTextField(String label, TextEditingController controller,
      IconData icon, [bool required = false, bool isPhone = false]) {
    return TextFormField(
      controller: controller,
      keyboardType: isPhone ? TextInputType.phone : TextInputType.text,
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: Icon(icon),
        border: const OutlineInputBorder(),
      ),
      validator: (value) {
        if (required && (value == null || value.isEmpty)) {
          return "Enter $label";
        }
        if (isPhone && value != null && value.length < 10) {
          return "Enter valid contact number";
        }
        return null;
      },
    );
  }
}
