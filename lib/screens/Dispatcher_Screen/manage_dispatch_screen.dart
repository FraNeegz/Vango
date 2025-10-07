import 'package:flutter/material.dart';

class ManageDispatchScreen extends StatelessWidget {
  const ManageDispatchScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Manage Dispatch"),
        backgroundColor: Colors.blue.shade700,
      ),
      body: const Center(
        child: Text(
          "Manage Dispatch Screen",
          style: TextStyle(fontSize: 18),
        ),
      ),
    );
  }
}
