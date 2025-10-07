import 'package:flutter/material.dart';

class TerminalOwnersList extends StatefulWidget {
  final String searchQuery;

  const TerminalOwnersList({super.key, required this.searchQuery});

  @override
  State<TerminalOwnersList> createState() => _TerminalOwnersListState();
}

class _TerminalOwnersListState extends State<TerminalOwnersList> {
  // Sample static data (replace with API later)
  final List<Map<String, String>> _owners = [
    {
      "id": "1",
      "name": "Juan Dela Cruz",
      "terminal": "Cubao Terminal",
      "contact": "09171234567",
    },
    {
      "id": "2",
      "name": "Maria Santos",
      "terminal": "Pasay Terminal",
      "contact": "09281234567",
    },
    {
      "id": "3",
      "name": "Pedro Reyes",
      "terminal": "Baguio Terminal",
      "contact": "09391234567",
    },
  ];

  @override
  Widget build(BuildContext context) {
    // Apply search filter
    final filteredOwners = _owners.where((owner) {
      final query = widget.searchQuery.toLowerCase();
      return owner["name"]!.toLowerCase().contains(query) ||
          owner["terminal"]!.toLowerCase().contains(query) ||
          owner["contact"]!.toLowerCase().contains(query);
    }).toList();

    if (filteredOwners.isEmpty) {
      return const Center(
        child: Text(
          "No terminal owners found.",
          style: TextStyle(fontSize: 16, color: Colors.black54),
        ),
      );
    }

    return SingleChildScrollView(
      child: DataTable(
        border: TableBorder.all(color: Colors.grey.shade300),
        headingRowColor:
            MaterialStateProperty.all<Color>(Colors.blue.shade50),
        columns: const [
          DataColumn(label: Text("ID")),
          DataColumn(label: Text("Name")),
          DataColumn(label: Text("Terminal")),
          DataColumn(label: Text("Contact")),
        ],
        rows: filteredOwners.map((owner) {
          return DataRow(cells: [
            DataCell(Text(owner["id"]!)),
            DataCell(Text(owner["name"]!)),
            DataCell(Text(owner["terminal"]!)),
            DataCell(Text(owner["contact"]!)),
          ]);
        }).toList(),
      ),
    );
  }
}
