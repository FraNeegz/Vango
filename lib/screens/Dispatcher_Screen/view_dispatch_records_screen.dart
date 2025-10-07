import 'package:flutter/material.dart';

class ViewDispatchRecordsScreen extends StatelessWidget {
  const ViewDispatchRecordsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("View Dispatch Records"),
        backgroundColor: Colors.blue.shade700,
      ),
      body: const Center(
        child: Text(
          "View Dispatch Records Screen",
          style: TextStyle(fontSize: 18),
        ),
      ),
    );
  }
}
