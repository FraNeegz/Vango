import 'package:flutter/material.dart';
import 'package:vangowebsite/service/owner_service/owner_add_driver_service.dart';

const Color colorBlue = Color(0xFF1D84B5);
const Color colorEmerald = Color(0xFF1F7895);

class OwnerAddDriverDialog extends StatefulWidget {
  final int terminalId;
  final int cooperativeId; // you can pass cooperative if needed
  final int vanId;         // you can pass vanId if needed

  const OwnerAddDriverDialog({
    super.key,
    required this.terminalId,
    required this.cooperativeId,
    required this.vanId,
  });

  @override
  State<OwnerAddDriverDialog> createState() => _OwnerAddDriverDialogState();
}

class _OwnerAddDriverDialogState extends State<OwnerAddDriverDialog> {
  final _formKey = GlobalKey<FormState>();

  final _username = TextEditingController();
  final _password = TextEditingController();
  final _firstname = TextEditingController();
  final _middlename = TextEditingController();
  final _lastname = TextEditingController();
  final _licenseNumber = TextEditingController();
  final _membershipId = TextEditingController();

  bool _submitting = false;

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _submitting = true);

    final result = await OwnerAddDriverService.addDriver(
      username: _username.text.trim(),
      password: _password.text,
      firstname: _firstname.text.trim(),
      middlename: _middlename.text.trim(),
      lastname: _lastname.text.trim(),
      licenseNumber: _licenseNumber.text.trim(),
      membershipIDNumber: _membershipId.text.trim(),
      vanId: widget.vanId,
      cooperativeId: widget.cooperativeId,
      terminalId: widget.terminalId,
    );

    setState(() => _submitting = false);

    if (!mounted) return;
    Navigator.pop(context, result); // return result to caller
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text("Add Driver"),
      content: SizedBox(
        width: 400,
        child: Form(
          key: _formKey,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextFormField(
                  controller: _username,
                  decoration: const InputDecoration(labelText: "Username"),
                  validator: (v) => v == null || v.isEmpty ? "Required" : null,
                ),
                TextFormField(
                  controller: _password,
                  obscureText: true,
                  decoration: const InputDecoration(labelText: "Password"),
                  validator: (v) => v == null || v.isEmpty ? "Required" : null,
                ),
                TextFormField(
                  controller: _firstname,
                  decoration: const InputDecoration(labelText: "First Name"),
                  validator: (v) => v == null || v.isEmpty ? "Required" : null,
                ),
                TextFormField(
                  controller: _middlename,
                  decoration: const InputDecoration(labelText: "Middle Name"),
                ),
                TextFormField(
                  controller: _lastname,
                  decoration: const InputDecoration(labelText: "Last Name"),
                  validator: (v) => v == null || v.isEmpty ? "Required" : null,
                ),
                TextFormField(
                  controller: _licenseNumber,
                  decoration: const InputDecoration(labelText: "License Number"),
                  validator: (v) => v == null || v.isEmpty ? "Required" : null,
                ),
                TextFormField(
                  controller: _membershipId,
                  decoration:
                      const InputDecoration(labelText: "Membership ID Number"),
                  validator: (v) => v == null || v.isEmpty ? "Required" : null,
                ),
              ],
            ),
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: _submitting ? null : () => Navigator.pop(context),
          child: const Text("Cancel"),
        ),
        ElevatedButton(
          style: ElevatedButton.styleFrom(backgroundColor: colorBlue),
          onPressed: _submitting ? null : _submit,
          child: _submitting
              ? const SizedBox(
                  width: 18,
                  height: 18,
                  child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2),
                )
              : const Text("Save"),
        ),
      ],
    );
  }
}
