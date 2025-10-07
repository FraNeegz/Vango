import 'package:flutter/material.dart';

class AddCargoScreen extends StatelessWidget {
  const AddCargoScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Add Cargo"),
        backgroundColor: Colors.blue.shade700,
      ),
      body: const Center(
        child: Text(
          "Add Cargo Screen",
          style: TextStyle(fontSize: 18),
        ),
      ),
    );
  }
}
