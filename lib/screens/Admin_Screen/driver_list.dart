import 'package:flutter/material.dart';
import 'package:vangowebsite/service/admin_service/driver_service.dart';
import 'package:vangowebsite/service/admin_service/terminal_service.dart';



const Color colorEmerald = Color(0xFF1F7895);
const Color colorBlue = Color(0xFF1D84B5);
const Color colorLightBlue = Color(0xFFE9F1F7);

class DriverList extends StatefulWidget {
  final String searchQuery;

  const DriverList({super.key, required this.searchQuery});

  @override
  State<DriverList> createState() => _DriverListState();
}

class _DriverListState extends State<DriverList> {
  List<Map<String, dynamic>> _drivers = [];
  List<Map<String, dynamic>> _filteredDrivers = [];
  List<Map<String, dynamic>> _terminals = [];
  int? _selectedTerminalId;
  bool _loading = true;

  static const String _uploadsBaseUrl = "https://vangoph.com/api/uploads/";

  @override
  void initState() {
    super.initState();
    _fetchTerminals();
  }

  @override
  void didUpdateWidget(covariant DriverList oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.searchQuery != widget.searchQuery) {
      _applyFilters();
    }
  }

  Future<void> _fetchTerminals() async {
    try {
      final terminals = await TerminalService.getAllTerminals();
      setState(() {
        _terminals = terminals;
        if (_terminals.isNotEmpty) {
          _selectedTerminalId = _terminals.first['terminalId'] as int;
        }
      });
      _fetchDrivers();
    } catch (e) {
      setState(() => _loading = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Error fetching terminals: $e")),
      );
    }
  }

  Future<void> _fetchDrivers() async {
    if (_selectedTerminalId == null) return;
    setState(() => _loading = true);

    try {
      final drivers =
          await DriverService.getDrivers(terminalId: _selectedTerminalId);
      if (!mounted) return;
      setState(() {
        _drivers = drivers;
        _filteredDrivers = drivers; // ✅ sync with main list
        _loading = false;
      });
      _applyFilters();
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _drivers = [];
        _filteredDrivers = [];
        _loading = false;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Error fetching drivers: $e")),
      );
    }
  }

  void _applyFilters() {
    final query = widget.searchQuery.toLowerCase();
    setState(() {
      _filteredDrivers = _drivers.where((d) {
        return (d['firstname']?.toString().toLowerCase() ?? '').contains(query) ||
            (d['lastname']?.toString().toLowerCase() ?? '').contains(query) ||
            (d['username']?.toString().toLowerCase() ?? '').contains(query) ||
            (d['van']?.toString().toLowerCase() ?? '').contains(query) ||
            (d['cooperative']?.toString().toLowerCase() ?? '').contains(query) ||
            (d['terminal']?.toString().toLowerCase() ?? '').contains(query) ||
            (d['status']?.toString().toLowerCase() ?? '').contains(query);
      }).toList();
    });
  }

  @override
  Widget build(BuildContext context) {
    return _loading
        ? const Center(child: CircularProgressIndicator(color: colorBlue))
        : Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // 🔽 Terminal filter dropdown
              if (_terminals.isNotEmpty)
                Padding(
                  padding: const EdgeInsets.only(bottom: 12.0),
                  child: DropdownButtonFormField<int>(
                    value: _selectedTerminalId,
                    items: _terminals
                        .map((t) => DropdownMenuItem<int>(
                              value: t['terminalId'] as int,
                              child: Text(t['terminalName'] ?? ''),
                            ))
                        .toList(),
                    onChanged: (val) {
                      setState(() => _selectedTerminalId = val);
                      _fetchDrivers();
                    },
                    decoration: InputDecoration(
                      hintText: "Filter by Terminal",
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                      contentPadding:
                          const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                    ),
                  ),
                ),

              // 📋 DataTable for drivers
              Expanded(
                child: _filteredDrivers.isEmpty
                    ? const Center(
                        child: Text("No drivers found.",
                            style: TextStyle(color: colorBlue)),
                      )
                    : Card(
                        elevation: 2,
                        child: SingleChildScrollView(
                          scrollDirection: Axis.vertical,
                          child: DataTable(
                            columnSpacing: 20,
                            horizontalMargin: 16,
                            columns: const [
                              DataColumn(label: Text("Name")),
                              DataColumn(label: Text("Username")),
                              DataColumn(label: Text("Van")),
                              DataColumn(label: Text("Cooperative")),
                              DataColumn(label: Text("Terminal")),
                              DataColumn(label: Text("Status")),
                            ],
                            rows: _filteredDrivers.map((d) {
                              return DataRow(cells: [
                                DataCell(Text(
                                    "${d['firstname'] ?? ''} ${d['lastname'] ?? ''}")),
                                DataCell(Text(d['username'] ?? '')),
                                DataCell(Text(d['van'] ?? '')),
                                DataCell(Text(d['cooperative'] ?? '')),
                                DataCell(Text(d['terminal'] ?? '')),
                                DataCell(Text(d['status'] ?? 'Inactive')),
                              ]);
                            }).toList(),
                          ),
                        ),
                      ),
              ),
            ],
          );
  }
}
