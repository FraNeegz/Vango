import 'package:flutter/material.dart';

class QueueDispatchScreen extends StatelessWidget {
  const QueueDispatchScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Queue Dispatch"),
        backgroundColor: Colors.blue.shade700,
      ),
      body: const Center(
        child: Text(
          "Queue Dispatch Screen",
          style: TextStyle(fontSize: 18),
        ),
      ),
    );
  }
}
