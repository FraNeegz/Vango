import 'dart:io' show File;
import 'dart:typed_data';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:vangowebsite/service/register_service/register_terminal_service.dart';

const Color colorEmerald = Color(0xFF1F7895);
const Color colorBlue = Color(0xFF1D84B5);
const Color colorLightBlue = Color(0xFFE9F1F7);

class RegisterTerminalWebPage extends StatefulWidget {
  const RegisterTerminalWebPage({super.key});

  @override
  State<RegisterTerminalWebPage> createState() =>
      _RegisterTerminalWebPageState();
}

class _RegisterTerminalWebPageState extends State<RegisterTerminalWebPage> {
  final _formKey = GlobalKey<FormState>();

  // controllers
  final TextEditingController _terminalNameController = TextEditingController();
  final TextEditingController _addressController = TextEditingController();
  final TextEditingController _usernameController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final TextEditingController _firstnameController = TextEditingController();
  final TextEditingController _middlenameController = TextEditingController();
  final TextEditingController _lastnameController = TextEditingController();
  final TextEditingController _birthdateController = TextEditingController();
  final TextEditingController _ownerAddressController = TextEditingController();
  final TextEditingController _contactNumberController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _permitDateController = TextEditingController();

  String? _selectedGender;
  File? _businessPermitFile;       // mobile
  XFile? _businessPermitWeb;       // web
  Uint8List? _webImageBytes;       // preview
  bool _isLoading = false;

  Future<void> _pickBusinessPermitImage() async {
    final picker = ImagePicker();
    final picked = await picker.pickImage(source: ImageSource.gallery);

    if (picked != null) {
      if (kIsWeb) {
        final bytes = await picked.readAsBytes();
        setState(() {
          _businessPermitWeb = picked;
          _webImageBytes = bytes;
          _businessPermitFile = null;
        });
      } else {
        setState(() {
          _businessPermitFile = File(picked.path);
          _businessPermitWeb = null;
          _webImageBytes = null;
        });
      }
    }
  }

  Future<void> _pickDate(TextEditingController controller) async {
    final picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(1950),
      lastDate: DateTime.now(),
    );
    if (picked != null) {
      controller.text = picked.toIso8601String().split("T").first;
    }
  }

  Future<void> _registerTerminal() async {
    if (_formKey.currentState!.validate()) {
      if (_selectedGender == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Please select a gender.")),
        );
        return;
      }
      if (_businessPermitFile == null && _businessPermitWeb == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Please upload the business permit.")),
        );
        return;
      }

      setState(() => _isLoading = true);

      final result = await RegisterTerminalService.registerTerminal(
        terminalName: _terminalNameController.text,
        address: _addressController.text,
        username: _usernameController.text,
        password: _passwordController.text,
        firstname: _firstnameController.text,
        middlename: _middlenameController.text,
        lastname: _lastnameController.text,
        gender: _selectedGender!,
        birthdate: _birthdateController.text,
        ownerAddress: _ownerAddressController.text,
        contactNumber: _contactNumberController.text,
        email: _emailController.text,
        dateOfBusinessPermitRegistration: _permitDateController.text,
        businessPermitFile: kIsWeb ? null : _businessPermitFile,
        businessPermitWeb: kIsWeb ? _businessPermitWeb : null,
      );

      setState(() => _isLoading = false);

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(result['message'] ?? "Unknown response")),
      );

      if (result['status'] == 'success') {
        Navigator.pop(context);
      }
    }
  }

  Widget _buildBusinessPermitField() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text("Business Permit",
            style: TextStyle(fontWeight: FontWeight.bold)),
        const SizedBox(height: 6),
        Row(
          children: [
            ElevatedButton.icon(
              icon: const Icon(Icons.upload_file),
              label: const Text("Upload"),
              style: ElevatedButton.styleFrom(backgroundColor: colorBlue),
              onPressed: _pickBusinessPermitImage,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                _businessPermitFile?.path.split('/').last ??
                    _businessPermitWeb?.name ??
                    "No file selected",
                style: const TextStyle(color: Colors.grey),
                overflow: TextOverflow.ellipsis,
              ),
            )
          ],
        ),
        if (_businessPermitFile != null || _webImageBytes != null)
          Padding(
            padding: const EdgeInsets.only(top: 12),
            child: Container(
              height: 180,
              decoration: BoxDecoration(
                border: Border.all(color: colorBlue, width: 1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: kIsWeb && _webImageBytes != null
                  ? Image.memory(_webImageBytes!, fit: BoxFit.cover)
                  : (_businessPermitFile != null
                      ? Image.file(_businessPermitFile!, fit: BoxFit.cover)
                      : const SizedBox()),
            ),
          ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: colorLightBlue,
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 600),
            child: Card(
              elevation: 6,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16)),
              child: Padding(
                padding: const EdgeInsets.all(32),
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const Text(
                        "Register Terminal",
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 28,
                          fontWeight: FontWeight.bold,
                          color: colorBlue,
                        ),
                      ),
                      const SizedBox(height: 24),
                      TextFormField(
                        controller: _terminalNameController,
                        decoration:
                            const InputDecoration(labelText: "Terminal Name"),
                        validator: (v) =>
                            v!.isEmpty ? "Enter terminal name" : null,
                      ),
                      TextFormField(
                        controller: _addressController,
                        decoration:
                            const InputDecoration(labelText: "Address"),
                        validator: (v) =>
                            v!.isEmpty ? "Enter address" : null,
                      ),
                      const SizedBox(height: 16),
                      _buildBusinessPermitField(),
                      const SizedBox(height: 24),

                      // Manager/Owner Info
                      TextFormField(
                        controller: _usernameController,
                        decoration:
                            const InputDecoration(labelText: "Username"),
                        validator: (v) =>
                            v!.isEmpty ? "Enter username" : null,
                      ),
                      TextFormField(
                        controller: _passwordController,
                        obscureText: true,
                        decoration:
                            const InputDecoration(labelText: "Password"),
                        validator: (v) =>
                            v!.isEmpty ? "Enter password" : null,
                      ),
                      TextFormField(
                        controller: _firstnameController,
                        decoration:
                            const InputDecoration(labelText: "First Name"),
                        validator: (v) =>
                            v!.isEmpty ? "Enter first name" : null,
                      ),
                      TextFormField(
                        controller: _middlenameController,
                        decoration:
                            const InputDecoration(labelText: "Middle Name"),
                      ),
                      TextFormField(
                        controller: _lastnameController,
                        decoration:
                            const InputDecoration(labelText: "Last Name"),
                        validator: (v) =>
                            v!.isEmpty ? "Enter last name" : null,
                      ),
                      const SizedBox(height: 16),
                      const Text("Gender",
                          style: TextStyle(fontWeight: FontWeight.bold)),
                      Row(
                        children: [
                          Expanded(
                            child: RadioListTile<String>(
                              title: const Text("Male"),
                              value: "Male",
                              groupValue: _selectedGender,
                              onChanged: (v) =>
                                  setState(() => _selectedGender = v),
                            ),
                          ),
                          Expanded(
                            child: RadioListTile<String>(
                              title: const Text("Female"),
                              value: "Female",
                              groupValue: _selectedGender,
                              onChanged: (v) =>
                                  setState(() => _selectedGender = v),
                            ),
                          ),
                        ],
                      ),
                      TextFormField(
                        controller: _birthdateController,
                        readOnly: true,
                        decoration: InputDecoration(
                          labelText: "Birthdate",
                          suffixIcon: IconButton(
                            icon: const Icon(Icons.calendar_today),
                            onPressed: () => _pickDate(_birthdateController),
                          ),
                        ),
                      ),
                      TextFormField(
                        controller: _ownerAddressController,
                        decoration: const InputDecoration(labelText: "Owner Address"),
                      ),
                      TextFormField(
                        controller: _contactNumberController,
                        decoration: const InputDecoration(labelText: "Contact Number"),
                      ),
                      TextFormField(
                        controller: _emailController,
                        decoration: const InputDecoration(labelText: "Email"),
                      ),
                      TextFormField(
                        controller: _permitDateController,
                        readOnly: true,
                        decoration: InputDecoration(
                          labelText: "Permit Registration Date",
                          suffixIcon: IconButton(
                            icon: const Icon(Icons.calendar_today),
                            onPressed: () => _pickDate(_permitDateController),
                          ),
                        ),
                      ),
                      const SizedBox(height: 20),
                      SizedBox(
                        height: 48,
                        child: ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: colorEmerald,
                            foregroundColor: Colors.white,
                            textStyle: const TextStyle(fontSize: 18),
                            shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12)),
                          ),
                          onPressed: _isLoading ? null : _registerTerminal,
                          child: _isLoading
                              ? const CircularProgressIndicator(
                                  color: Colors.white)
                              : const Text("Register"),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
