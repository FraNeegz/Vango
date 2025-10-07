import 'package:flutter/material.dart';

class ViewCargoRecordsScreen extends StatelessWidget {
  const ViewCargoRecordsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("View Cargo Records"),
        backgroundColor: Colors.blue.shade700,
      ),
      body: const Center(
        child: Text(
          "View Cargo Records Screen",
          style: TextStyle(fontSize: 18),
        ),
      ),
    );
  }
}
