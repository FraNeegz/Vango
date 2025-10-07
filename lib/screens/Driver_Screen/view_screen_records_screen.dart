import 'package:flutter/material.dart';


// Color palette
const Color colorEmerald = Color(0xFF1F7895);
const Color colorBlue = Color(0xFF1D84B5);
const Color colorLightBlue = Color(0xFFE9F1F7);

class ViewTripRecordsScreen extends StatefulWidget {
  final String driverFullName;

  const ViewTripRecordsScreen({super.key, required this.driverFullName});

  @override
  State<ViewTripRecordsScreen> createState() => _ViewTripRecordsScreenState();
}

class _ViewTripRecordsScreenState extends State<ViewTripRecordsScreen> {
  List<Map<String, dynamic>> _tripRecords = [];
  bool _isLoading = true;
  String? _errorMessage;
/*
  @override
  void initState() {
    super.initState();
    _fetchTripRecords();
  }

  Future<void> _fetchTripRecords() async {
    try {
      final records =
          await TripRecordsService.getTripRecords(widget.driverFullName);
      setState(() {
        _tripRecords = records;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _tripRecords = [];
        _isLoading = false;
        _errorMessage = e.toString();
      });
    }
  }
*/
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: colorLightBlue,
      appBar: AppBar(
        backgroundColor: colorEmerald,
        title: Text("Trip Records - ${widget.driverFullName}"),
      ),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Container(
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
            boxShadow: const [
              BoxShadow(
                color: Colors.black12,
                blurRadius: 8,
                offset: Offset(0, 4),
              ),
            ],
          ),
          child: _isLoading
              ? const Center(
                  child: CircularProgressIndicator(color: colorBlue),
                )
              : _errorMessage != null
                  ? Center(
                      child: Text(
                        "Error: $_errorMessage",
                        style: const TextStyle(color: Colors.red, fontSize: 16),
                        textAlign: TextAlign.center,
                      ),
                    )
                  : _tripRecords.isEmpty
                      ? const Center(
                          child: Text(
                            "No trip records found.",
                            style: TextStyle(color: colorBlue, fontSize: 18),
                          ),
                        )
                      : SingleChildScrollView(
                          scrollDirection: Axis.horizontal,
                          child: DataTable(
                            headingRowColor:
                                WidgetStateProperty.all(colorBlue.withOpacity(0.1)),
                            columns: const [
                              DataColumn(label: Text("Destination")),
                              DataColumn(label: Text("Terminal")),
                              DataColumn(label: Text("Driver")),
                              DataColumn(label: Text("Plate Number")),
                              DataColumn(label: Text("Cooperative")),
                              DataColumn(label: Text("Date")),
                              DataColumn(label: Text("Arrival")),
                              DataColumn(label: Text("Departure")),
                              DataColumn(label: Text("Male Qty")),
                              DataColumn(label: Text("Female Qty")),
                              DataColumn(label: Text("Ticket No.")),
                            ],
                            rows: _tripRecords.map((record) {
                              return DataRow(
                                cells: [
                                  DataCell(Text(record['destination'] ?? '')),
                                  DataCell(Text(record['terminalName'] ?? '')),
                                  DataCell(Text(record['driverName'] ?? '')),
                                  DataCell(Text(record['plateNum'] ?? '')),
                                  DataCell(Text(record['cooperativeName'] ?? '')),
                                  DataCell(Text(record['date'] ?? '')),
                                  DataCell(Text(record['arrival'] ?? '')),
                                  DataCell(Text(record['departure'] ?? '')),
                                  DataCell(Text(record['maleQuantity']?.toString() ?? '0')),
                                  DataCell(Text(record['femaleQuantity']?.toString() ?? '0')),
                                  DataCell(Text(record['ticketNum'] ?? '')),
                                ],
                              );
                            }).toList(),
                          ),
                        ),
        ),
      ),
    );
  }
}
