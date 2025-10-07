import 'package:flutter/material.dart';
import 'package:vangowebsite/service/manager_service/cargo_record_service.dart';

// Color palette
const Color colorEmerald = Color(0xFF1F7895);
const Color colorBlue = Color(0xFF1D84B5);
const Color colorLightBlue = Color(0xFFE9F1F7);

class CargoRecordsList extends StatefulWidget {
  final int terminalId;
  final String terminalName;
  final String searchQuery; // ✅ controlled by ManagerDashboard

  const CargoRecordsList({
    super.key,
    required this.terminalId,
    required this.terminalName,
    required this.searchQuery,
  });

  @override
  State<CargoRecordsList> createState() => _CargoRecordsListState();
}

class _CargoRecordsListState extends State<CargoRecordsList> {
  List<Map<String, dynamic>> _cargoRecords = [];
  List<Map<String, dynamic>> _filteredCargoRecords = [];
  bool _loading = true;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _fetchCargoRecords();
  }

  @override
  void didUpdateWidget(covariant CargoRecordsList oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.searchQuery != widget.searchQuery) {
      _filter(widget.searchQuery);
    }
  }

  Future<void> _fetchCargoRecords() async {
    setState(() {
      _loading = true;
      _errorMessage = null;
    });

    final response = await CargoRecordService.getCargoRecords(widget.terminalId);

    if (response["success"] == true && response["cargo"] != null) {
      final cargoList = List<Map<String, dynamic>>.from(response["cargo"]);
      setState(() {
        _cargoRecords = cargoList;
        _filteredCargoRecords = cargoList;
        _loading = false;
      });
    } else {
      setState(() {
        _errorMessage = response["message"] ?? "Unknown error fetching cargo records";
        _loading = false;
      });
    }
  }

  void _filter(String query) {
    final lower = query.toLowerCase();
    setState(() {
      _filteredCargoRecords = _cargoRecords.where((c) {
        return (c["item"]?.toString().toLowerCase() ?? '').contains(lower) ||
            (c["quantity"]?.toString().toLowerCase() ?? '').contains(lower) ||
            (c["date"]?.toString().toLowerCase() ?? '').contains(lower) ||
            (c["sender"]?.toString().toLowerCase() ?? '').contains(lower) ||
            (c["receiver"]?.toString().toLowerCase() ?? '').contains(lower) ||
            (c["driverFullName"]?.toString().toLowerCase() ?? '').contains(lower) ||
            (c["plateNum"]?.toString().toLowerCase() ?? '').contains(lower) ||
            (c["terminalName"]?.toString().toLowerCase() ?? '').contains(lower);
      }).toList();
    });
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const Center(child: CircularProgressIndicator(color: colorBlue));
    }
    if (_errorMessage != null) {
      return Center(
        child: Text(
          _errorMessage!,
          style: const TextStyle(color: Colors.red),
        ),
      );
    }
    if (_filteredCargoRecords.isEmpty) {
      return const Center(
        child: Text(
          "No cargo records found.",
          style: TextStyle(color: colorBlue),
        ),
      );
    }

    return Card(
      elevation: 2,
      child: SingleChildScrollView(
        scrollDirection: Axis.vertical,
        child: DataTable(
          columnSpacing: 20,
          horizontalMargin: 16,
          columns: const [
            DataColumn(label: Text("Item")),
            DataColumn(label: Text("Quantity")),
            DataColumn(label: Text("Date")),
            DataColumn(label: Text("Sender")),
            DataColumn(label: Text("Receiver")),
            DataColumn(label: Text("Driver")),
            DataColumn(label: Text("Van")),
            DataColumn(label: Text("Terminal")),
          ],
          rows: _filteredCargoRecords.map((c) {
            return DataRow(cells: [
              DataCell(Text(c["item"]?.toString() ?? "")),
              DataCell(Text(c["quantity"]?.toString() ?? "")),
              DataCell(Text(c["date"]?.toString() ?? "")),
              DataCell(Text(c["sender"]?.toString() ?? "")),
              DataCell(Text(c["receiver"]?.toString() ?? "")),
              DataCell(Text(c["driverFullName"]?.toString() ?? "-")),
              DataCell(Text(c["plateNum"]?.toString() ?? "-")),
              DataCell(Text(c["terminalName"]?.toString() ?? widget.terminalName)),
            ]);
          }).toList(),
        ),
      ),
    );
  }
}
