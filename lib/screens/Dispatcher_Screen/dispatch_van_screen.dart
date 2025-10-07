import 'package:flutter/material.dart';

class DispatchVanScreen extends StatelessWidget {
  const DispatchVanScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Dispatch Van"),
        backgroundColor: Colors.blue.shade700,
      ),
      body: const Center(
        child: Text(
          "Dispatch Van Screen",
          style: TextStyle(fontSize: 18),
        ),
      ),
    );
  }
}
