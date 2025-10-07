import 'package:flutter/material.dart';
import 'package:vangowebsite/service/owner_service/owner_add_dispatcher_service.dart';


const Color colorBlue = Color(0xFF1D84B5);

class OwnerAddDispatcherDialog extends StatefulWidget {
  final int terminalId;
  const OwnerAddDispatcherDialog({super.key, required this.terminalId});

  @override
  State<OwnerAddDispatcherDialog> createState() => _OwnerAddDispatcherDialogState();
}

class _OwnerAddDispatcherDialogState extends State<OwnerAddDispatcherDialog> {
  final _formKey = GlobalKey<FormState>();

  final TextEditingController _usernameController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final TextEditingController _firstnameController = TextEditingController();
  final TextEditingController _middlenameController = TextEditingController();
  final TextEditingController _lastnameController = TextEditingController();
  final TextEditingController _genderController = TextEditingController();
  final TextEditingController _birthdateController = TextEditingController();
  final TextEditingController _addressController = TextEditingController();
  final TextEditingController _contactController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();

  bool _loading = false;

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _loading = true);

    final result = await OwnerAddDispatcherService.addDispatcher(
      username: _usernameController.text.trim(),
      password: _passwordController.text.trim(),
      firstname: _firstnameController.text.trim(),
      middlename: _middlenameController.text.trim().isEmpty
          ? null
          : _middlenameController.text.trim(),
      lastname: _lastnameController.text.trim(),
      gender: _genderController.text.trim(),
      birthdate: _birthdateController.text.trim().isEmpty
          ? null
          : _birthdateController.text.trim(),
      address: _addressController.text.trim(),
      contactNumber: _contactController.text.trim(),
      email: _emailController.text.trim(),
      terminalId: widget.terminalId,
    );

    setState(() => _loading = false);

    if (!mounted) return;
    Navigator.pop(context, result);
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text("Add Dispatcher"),
      content: SingleChildScrollView(
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              _buildTextField(_usernameController, "Username", true),
              _buildTextField(_passwordController, "Password", true, obscure: true),
              _buildTextField(_firstnameController, "First Name", true),
              _buildTextField(_middlenameController, "Middle Name", false),
              _buildTextField(_lastnameController, "Last Name", true),
              _buildTextField(_genderController, "Gender", false),
              _buildTextField(_birthdateController, "Birthdate (YYYY-MM-DD)", false),
              _buildTextField(_addressController, "Address", false),
              _buildTextField(_contactController, "Contact Number", false),
              _buildTextField(_emailController, "Email", false),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: _loading ? null : () => Navigator.pop(context),
          child: const Text("Cancel"),
        ),
        ElevatedButton(
          style: ElevatedButton.styleFrom(backgroundColor: colorBlue),
          onPressed: _loading ? null : _submit,
          child: _loading
              ? const SizedBox(
                  width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2))
              : const Text("Save"),
        ),
      ],
    );
  }

  Widget _buildTextField(TextEditingController controller, String label, bool required,
      {bool obscure = false}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: TextFormField(
        controller: controller,
        obscureText: obscure,
        decoration: InputDecoration(
          labelText: label,
          border: const OutlineInputBorder(),
        ),
        validator: required
            ? (value) => value == null || value.trim().isEmpty ? "Required" : null
            : null,
      ),
    );
  }
}
