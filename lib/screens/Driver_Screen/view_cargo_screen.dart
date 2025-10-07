import 'package:flutter/material.dart';


// Color palette
const Color colorEmerald = Color(0xFF1F7895);
const Color colorBlue = Color(0xFF1D84B5);
const Color colorLightBlue = Color(0xFFE9F1F7);

class ViewCargoScreen extends StatefulWidget {
  final String driverFullName;

  const ViewCargoScreen({super.key, required this.driverFullName});

  @override
  State<ViewCargoScreen> createState() => _ViewCargoScreenState();
}

class _ViewCargoScreenState extends State<ViewCargoScreen> {
  List<Map<String, dynamic>> _cargoList = [];
  bool _isLoading = true;
  String? _errorMessage;
/*
  @override
  void initState() {
    super.initState();
    _fetchCargoData();
  }

  Future<void> _fetchCargoData() async {
    try {
      final results = await CargoService.getCargoByDriver(widget.driverFullName);
      setState(() {
        _cargoList = results;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _errorMessage = e.toString();
        _isLoading = false;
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
        title: Text("Cargo Records - ${widget.driverFullName}"),
      ),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Container(
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
            boxShadow: const [
              BoxShadow(color: Colors.black12, blurRadius: 8, offset: Offset(0, 4)),
            ],
          ),
          child: _isLoading
              ? const Center(child: CircularProgressIndicator())
              : _errorMessage != null
                  ? Center(
                      child: Text(
                        _errorMessage!,
                        style: const TextStyle(color: Colors.red, fontSize: 16),
                      ),
                    )
                  : _cargoList.isEmpty
                      ? const Center(
                          child: Text(
                            "No cargo records found.",
                            style: TextStyle(color: colorBlue, fontSize: 18),
                          ),
                        )
                      : SingleChildScrollView(
                          scrollDirection: Axis.horizontal,
                          child: DataTable(
                            headingRowColor: WidgetStateProperty.all(colorBlue.withOpacity(0.1)),
                            columns: const [
                              DataColumn(label: Text("Item")),
                              DataColumn(label: Text("Quantity")),
                              DataColumn(label: Text("Date")),
                              DataColumn(label: Text("Sender")),
                              DataColumn(label: Text("Receiver")),
                              DataColumn(label: Text("Terminal")),
                              DataColumn(label: Text("Driver")),
                              DataColumn(label: Text("Van Plate")),
                            ],
                            rows: _cargoList.map((cargo) {
                              return DataRow(
                                cells: [
                                  DataCell(Text(cargo['item'] ?? '')),
                                  DataCell(Text(cargo['quantity']?.toString() ?? '')),
                                  DataCell(Text(cargo['date'] ?? '')),
                                  DataCell(Text(cargo['sender'] ?? '')),
                                  DataCell(Text(cargo['receiver'] ?? '')),
                                  DataCell(Text(cargo['terminalName'] ?? '')),
                                  DataCell(Text(cargo['driverName'] ?? '')),
                                  DataCell(Text(cargo['plateNum'] ?? '')),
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
