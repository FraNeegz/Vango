import 'dart:io' show File;
import 'dart:typed_data';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:vangowebsite/service/owner_service/owner_add_van_service.dart';

const Color colorBlue = Color(0xFF1D84B5);

class OwnerAddVanDialog extends StatefulWidget {
  final int terminalId;

  const OwnerAddVanDialog({super.key, required this.terminalId});

  @override
  State<OwnerAddVanDialog> createState() => _OwnerAddVanDialogState();
}

class _OwnerAddVanDialogState extends State<OwnerAddVanDialog> {
  final _formKey = GlobalKey<FormState>();

  final _plateNum = TextEditingController();
  final _cooperative = TextEditingController();
  final _capacity = TextEditingController();

  bool _submitting = false;

  // Mobile/Desktop files
  File? _orImage;
  File? _crImage;

  // Web bytes
  Uint8List? _orBytes;
  Uint8List? _crBytes;

  Future<void> _pickImage(bool isOr) async {
    final picked = await ImagePicker().pickImage(source: ImageSource.gallery);
    if (picked != null) {
      if (kIsWeb) {
        final bytes = await picked.readAsBytes();
        setState(() {
          if (isOr) {
            _orBytes = bytes;
          } else {
            _crBytes = bytes;
          }
        });
      } else {
        setState(() {
          if (isOr) {
            _orImage = File(picked.path);
          } else {
            _crImage = File(picked.path);
          }
        });
      }
    }
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    // Validate that both images are present
    final missingImages = (kIsWeb && (_orBytes == null || _crBytes == null)) ||
        (!kIsWeb && (_orImage == null || _crImage == null));

    if (missingImages) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Please upload OR and CR images")),
      );
      return;
    }

    setState(() => _submitting = true);

    try {
      final result = await OwnerAddVanService.addVan(
        plateNum: _plateNum.text.trim(),
        cooperative: _cooperative.text.trim(),
        quantity: int.parse(_capacity.text.trim()),
        terminalId: widget.terminalId,
        status: "Active",
        orImagePath: _orImage?.path,
        crImagePath: _crImage?.path,
        orBytes: _orBytes,
        crBytes: _crBytes,
      );

      if (!mounted) return;
      Navigator.pop(context, result);
    } catch (e) {
      if (!mounted) return;
      Navigator.pop(context, {
        "success": false,
        "message": e.toString(),
      });
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 400),
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Form(
            key: _formKey,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text(
                    "➕ Add Van",
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 16),

                  // Plate number
                  TextFormField(
                    controller: _plateNum,
                    decoration: const InputDecoration(
                      labelText: "Plate Number",
                      border: OutlineInputBorder(),
                    ),
                    validator: (v) =>
                        v == null || v.isEmpty ? "Enter plate number" : null,
                  ),
                  const SizedBox(height: 12),

                  // Cooperative
                  TextFormField(
                    controller: _cooperative,
                    decoration: const InputDecoration(
                      labelText: "Cooperative",
                      border: OutlineInputBorder(),
                    ),
                    validator: (v) =>
                        v == null || v.isEmpty ? "Enter cooperative" : null,
                  ),
                  const SizedBox(height: 12),

                  // Capacity
                  TextFormField(
                    controller: _capacity,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                      labelText: "Seating Capacity",
                      border: OutlineInputBorder(),
                    ),
                    validator: (v) =>
                        v == null || v.isEmpty ? "Enter seating capacity" : null,
                  ),
                  const SizedBox(height: 16),

                  // OR upload
                  Row(
                    children: [
                      Expanded(
                        child: ElevatedButton(
                          onPressed: () => _pickImage(true),
                          style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.orange),
                          child: Text(
                            (kIsWeb
                                    ? _orBytes != null
                                    : _orImage != null)
                                ? "OR Selected ✔"
                                : "Upload OR Image",
                            style: const TextStyle(color: Colors.white),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),

                  // CR upload
                  Row(
                    children: [
                      Expanded(
                        child: ElevatedButton(
                          onPressed: () => _pickImage(false),
                          style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.orange),
                          child: Text(
                            (kIsWeb
                                    ? _crBytes != null
                                    : _crImage != null)
                                ? "CR Selected ✔"
                                : "Upload CR Image",
                            style: const TextStyle(color: Colors.white),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),

                  // Submit button
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: colorBlue,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8)),
                      ),
                      onPressed: _submitting ? null : _submit,
                      child: _submitting
                          ? const CircularProgressIndicator(color: Colors.white)
                          : const Text(
                              "Add Van",
                              style: TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.bold),
                            ),
                    ),
                  )
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
