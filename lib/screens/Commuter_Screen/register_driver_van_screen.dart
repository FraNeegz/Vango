import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:vangowebsite/service/common_service/register_get_cooperatives_service.dart';
import 'package:vangowebsite/service/common_service/register_get_terminal_service.dart';
import 'package:vangowebsite/service/register_service/register_van_driver_service.dart';


const Color colorEmerald = Color(0xFF1F7895);
const Color colorBlue = Color(0xFF1D84B5);
const Color colorLightBlue = Color(0xFFE9F1F7);

class RegisterDriverAndVanScreen extends StatefulWidget {
  const RegisterDriverAndVanScreen({super.key});

  @override
  State<RegisterDriverAndVanScreen> createState() =>
      _RegisterDriverAndVanScreenState();
}

class _RegisterDriverAndVanScreenState
    extends State<RegisterDriverAndVanScreen> {
  final _formKey = GlobalKey<FormState>();
  final PageController _pageController = PageController();

  // Text controllers
  final _usernameController = TextEditingController();
  final _passwordController = TextEditingController();
  final _firstnameController = TextEditingController();
  final _middlenameController = TextEditingController();
  final _lastnameController = TextEditingController();
  final _plateNumController = TextEditingController();
  final _quantityController = TextEditingController();

  int? _selectedTerminalId;
  int? _selectedCoopId;
  List<Map<String, dynamic>> _terminals = [];
  List<Map<String, dynamic>> _cooperatives = [];

  bool _loading = false;

  // Images
  File? _licenseImage, _membershipIdImage, _orImage, _crImage;

  // Service instances
  late RegisterDriverVanService _registerService;
  late RegisterGetTerminalService _terminalService;
  late RegisterGetCooperativeService _coopService;

  @override
  void initState() {
    super.initState();

    // ✅ No need to pass baseUrl anymore since services have it inside
    _registerService = RegisterDriverVanService();
    _terminalService = RegisterGetTerminalService();
    _coopService = RegisterGetCooperativeService();

    _fetchTerminals();
  }

  Future<void> _fetchTerminals() async {
    try {
      final list = await _terminalService.getTerminals();
      setState(() => _terminals = list);
    } catch (e) {
      _snack("Failed to load terminals: $e");
    }
  }

  Future<void> _fetchCoops(int terminalId) async {
    try {
      final list = await _coopService.getCooperativesByTerminal(terminalId);
      setState(() {
        _cooperatives = list;
        _selectedCoopId = null;
      });
    } catch (e) {
      _snack("Failed to load cooperatives: $e");
    }
  }

  Future<void> _pickImage(void Function(File) onPick) async {
    final picker = ImagePicker();
    final picked =
        await picker.pickImage(source: ImageSource.gallery, imageQuality: 80);
    if (picked != null) onPick(File(picked.path));
  }

  Future<void> _submitRequest() async {
  if (!_formKey.currentState!.validate()) return;
  if (_selectedTerminalId == null) return _snack("Please select a terminal");
  if (_selectedCoopId == null) return _snack("Please select a cooperative");
  if (_licenseImage == null) return _snack("License photo is required");
  if (_membershipIdImage == null) {
    return _snack("Membership ID photo is required");
  }

  setState(() => _loading = true);

  final coopName = _cooperatives
      .firstWhere((c) => c['cooperativeId'] == _selectedCoopId)['name'];

  // Get full JSON result, not just a bool
  final result = await _registerService.registerDriverVan(
    fields: {
      'username': _usernameController.text,
      'password': _passwordController.text,
      'firstname': _firstnameController.text,
      'middlename': _middlenameController.text,
      'lastname': _lastnameController.text,
      'terminalId': _selectedTerminalId.toString(),
      'cooperative': coopName,
      'plateNum': _plateNumController.text,
      'quantity': _quantityController.text,
    },
    files: {
      'licenseNumber': _licenseImage!,
      'membershipIdNumber': _membershipIdImage!,
      if (_orImage != null) 'orNumber': _orImage!,
      if (_crImage != null) 'crNumber': _crImage!,
    },
  );

  setState(() => _loading = false);

  if (!mounted) return;

  final success = result["success"] == true;
  final msg = result["message"] ?? "Unknown error";

  ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(
      content: Text(success ? "✅ $msg" : "❌ $msg"),
    ),
  );
}
 

  void _snack(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
  }

  Widget _buildImageField(
      String label, File? image, void Function(File) onPick) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(fontSize: 16)),
        const SizedBox(height: 8),
        Row(
          children: [
            ElevatedButton.icon(
              onPressed: () => _pickImage(onPick),
              icon: const Icon(Icons.upload),
              label: const Text("Upload"),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Text(
                image == null ? "No image selected" : image.path.split('/').last,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                    color: image == null ? Colors.grey : colorEmerald),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
      ],
    );
  }

  Widget _personalForm() {
    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text("Personal Information",
              style: TextStyle(
                  fontSize: 22, fontWeight: FontWeight.bold, color: colorBlue)),
          const SizedBox(height: 16),
          TextFormField(
            controller: _usernameController,
            decoration: const InputDecoration(labelText: "Username"),
            validator: (v) => v!.isEmpty ? "Enter username" : null,
          ),
          TextFormField(
            controller: _passwordController,
            decoration: const InputDecoration(labelText: "Password"),
            obscureText: true,
            validator: (v) => v!.isEmpty ? "Enter password" : null,
          ),
          TextFormField(
            controller: _firstnameController,
            decoration: const InputDecoration(labelText: "First Name"),
            validator: (v) => v!.isEmpty ? "Enter first name" : null,
          ),
          TextFormField(
            controller: _middlenameController,
            decoration: const InputDecoration(labelText: "Middle Name"),
          ),
          TextFormField(
            controller: _lastnameController,
            decoration: const InputDecoration(labelText: "Last Name"),
            validator: (v) => v!.isEmpty ? "Enter last name" : null,
          ),
          const SizedBox(height: 16),
          _buildImageField("License (Photo)", _licenseImage,
              (f) => setState(() => _licenseImage = f)),
          _buildImageField("Membership ID (Photo)", _membershipIdImage,
              (f) => setState(() => _membershipIdImage = f)),
        ],
      ),
    );
  }

  Widget _vanForm() {
    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text("Van Information",
              style: TextStyle(
                  fontSize: 22, fontWeight: FontWeight.bold, color: colorBlue)),
          const SizedBox(height: 16),
          TextFormField(
            controller: _plateNumController,
            decoration: const InputDecoration(labelText: "Van Plate Number"),
            validator: (v) => v!.isEmpty ? "Enter plate number" : null,
          ),
          TextFormField(
            controller: _quantityController,
            decoration: const InputDecoration(labelText: "Quantity"),
            keyboardType: TextInputType.number,
            validator: (v) => v!.isEmpty ? "Enter quantity" : null,
          ),
          _buildImageField("OR (Photo)", _orImage,
              (f) => setState(() => _orImage = f)),
          _buildImageField("CR (Photo)", _crImage,
              (f) => setState(() => _crImage = f)),

          DropdownButtonFormField<int>(
            value: _selectedTerminalId,
            hint: const Text("Select Terminal"),
            items: _terminals
                .map((t) => DropdownMenuItem<int>(
                      value: t['terminalId'] as int,
                      child: Text(t['terminalName'] as String),
                    ))
                .toList(),
            onChanged: (val) {
              setState(() => _selectedTerminalId = val);
              if (val != null) _fetchCoops(val);
            },
            validator: (v) => v == null ? "Select terminal" : null,
          ),

          const SizedBox(height: 12),

          DropdownButtonFormField<int>(
            value: _selectedCoopId,
            hint: const Text("Select Cooperative"),
            items: _cooperatives
                .map((c) => DropdownMenuItem<int>(
                      value: c['cooperativeId'] as int,
                      child: Text(c['name'] as String),
                    ))
                .toList(),
            onChanged: (val) => setState(() => _selectedCoopId = val),
            validator: (v) => v == null ? "Select cooperative" : null,
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: colorLightBlue,
      body: Center(
        child: Container(
          constraints: const BoxConstraints(maxWidth: 800),
          padding: const EdgeInsets.all(24),
          child: Card(
            elevation: 6,
            shape:
                RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            child: Padding(
              padding: const EdgeInsets.all(32),
              child: Form(
                key: _formKey,
                child: Column(
                  children: [
                    const Text("Driver & Van Registration",
                        style: TextStyle(
                            fontSize: 28,
                            fontWeight: FontWeight.bold,
                            color: colorBlue)),
                    const SizedBox(height: 24),
                    Expanded(
                      child: PageView(
                        controller: _pageController,
                        physics: const NeverScrollableScrollPhysics(),
                        children: [
                          _personalForm(),
                          _vanForm(),
                        ],
                      ),
                    ),
                    const SizedBox(height: 24),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        ElevatedButton(
                          onPressed: () {
                            _pageController.previousPage(
                                duration: const Duration(milliseconds: 300),
                                curve: Curves.easeInOut);
                          },
                          style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.grey),
                          child: const Text("Back"),
                        ),
                        ElevatedButton(
                          onPressed: () {
                            if (_pageController.page == 0) {
                              _pageController.nextPage(
                                  duration: const Duration(milliseconds: 300),
                                  curve: Curves.easeInOut);
                            } else {
                              _submitRequest();
                            }
                          },
                          style: ElevatedButton.styleFrom(
                              backgroundColor: colorBlue),
                          child: Text(
                              _pageController.hasClients &&
                                      _pageController.page == 1
                                  ? (_loading ? "Submitting..." : "Submit")
                                  : "Next"),
                        )
                      ],
                    )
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
