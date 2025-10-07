import 'package:flutter/material.dart';
import 'package:vangowebsite/service/owner_service/owner_add_cooperative_service.dart';

const Color colorBlue = Color(0xFF1D84B5);

class OwnerAddCooperativeDialog extends StatefulWidget {
  final int terminalId; // not used in DB schema, but passed for consistency
  const OwnerAddCooperativeDialog({super.key, required this.terminalId});

  @override
  State<OwnerAddCooperativeDialog> createState() =>
      _OwnerAddCooperativeDialogState();
}

class _OwnerAddCooperativeDialogState extends State<OwnerAddCooperativeDialog> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _addressController = TextEditingController();
  String _status = "active";
  bool _loading = false;

  Future<void> _onSave() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _loading = true);

    final service = OwnerAddCooperativeService(baseUrl: "https://vangoph.com/api");
    final result = await service.addCooperative(
      name: _nameController.text.trim(),
      address: _addressController.text.trim(),
      status: _status,
    );

    if (!mounted) return;
    Navigator.of(context).pop(result);
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text("Add Cooperative"),
      content: Form(
        key: _formKey,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextFormField(
                controller: _nameController,
                decoration: const InputDecoration(labelText: "Name"),
                validator: (val) =>
                    val == null || val.isEmpty ? "Enter cooperative name" : null,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _addressController,
                decoration: const InputDecoration(labelText: "Address"),
                validator: (val) =>
                    val == null || val.isEmpty ? "Enter cooperative address" : null,
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<String>(
                value: _status,
                decoration: const InputDecoration(labelText: "Status"),
                items: const [
                  DropdownMenuItem(value: "active", child: Text("Active")),
                  DropdownMenuItem(value: "inactive", child: Text("Inactive")),
                ],
                onChanged: (val) {
                  if (val != null) setState(() => _status = val);
                },
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: _loading ? null : () => Navigator.of(context).pop(),
          child: const Text("Cancel"),
        ),
        ElevatedButton(
          onPressed: _loading ? null : _onSave,
          style: ElevatedButton.styleFrom(
            backgroundColor: colorBlue,
          ),
          child: _loading
              ? const SizedBox(
                  width: 18,
                  height: 18,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: Colors.white,
                  ),
                )
              : const Text(
                  "Save",
                  style: TextStyle(color: Colors.white),
                ),
        ),
      ],
    );
  }
}
