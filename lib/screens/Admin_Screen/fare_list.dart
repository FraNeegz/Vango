import 'package:flutter/material.dart';
import 'package:vangowebsite/service/admin_service/fare_service.dart';

// Color palette
const Color colorEmerald = Color(0xFF1F7895);
const Color colorBlue = Color(0xFF1D84B5);
const Color colorLightBlue = Color(0xFFE9F1F7);

class ViewFaresPage extends StatefulWidget {
  final String searchQuery;

  const ViewFaresPage({super.key, required this.searchQuery});

  @override
  State<ViewFaresPage> createState() => _ViewFaresPageState();
}

class _ViewFaresPageState extends State<ViewFaresPage> {
  List<Map<String, dynamic>> _fareData = [];
  List<Map<String, dynamic>> _filteredFares = [];
  List<Map<String, dynamic>> _terminals = [];
  List<String> _destinations = [];
  int? _selectedTerminalId;
  String? _selectedDestination;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _fetchTerminals();
  }

  @override
  void didUpdateWidget(covariant ViewFaresPage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.searchQuery != widget.searchQuery) {
      _applyFilters();
    }
  }

  Future<void> _fetchTerminals() async {
    try {
      final terminals = await ViewFaresService.getTerminals();
      setState(() {
        _terminals = terminals;
        if (_terminals.isNotEmpty) {
          _selectedTerminalId = _terminals.first['terminalId'];
        }
      });
      _fetchDestinations();
    } catch (e) {
      setState(() => _loading = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Error fetching terminals: $e")),
      );
    }
  }

  Future<void> _fetchDestinations() async {
    if (_selectedTerminalId == null) return;
    try {
      final destinations =
          await ViewFaresService.getDestinations(_selectedTerminalId!);
      setState(() {
        _destinations = destinations;
        _selectedDestination =
            _destinations.isNotEmpty ? _destinations.first : null;
      });
      _fetchFareData();
    } catch (e) {
      setState(() => _loading = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Error fetching destinations: $e")),
      );
    }
  }

  Future<void> _fetchFareData() async {
    if (_selectedTerminalId == null) return;

    setState(() => _loading = true);

    try {
      final fares = await ViewFaresService.getFares(
        _selectedTerminalId!,
        _selectedDestination,
      );
      if (!mounted) return;
      setState(() {
        _fareData = fares;
        _filteredFares = fares; // ✅ keep filtered in sync
        _loading = false;
      });
      _applyFilters();
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _fareData = [];
        _filteredFares = [];
        _loading = false;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Error fetching fares: $e")),
      );
    }
  }

  void _applyFilters() {
    final query = widget.searchQuery.toLowerCase();
    setState(() {
      _filteredFares = _fareData.where((f) {
        return (f['destination']?.toString().toLowerCase() ?? '')
                .contains(query) ||
            (f['category']?.toString().toLowerCase() ?? '')
                .contains(query) ||
            (f['fare']?.toString().toLowerCase() ?? '')
                .contains(query);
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
              // Terminal dropdown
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
                      _fetchDestinations();
                    },
                    decoration: InputDecoration(
                      hintText: "Filter by Terminal",
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                      contentPadding: const EdgeInsets.symmetric(
                          horizontal: 12, vertical: 8),
                    ),
                  ),
                ),

              // Destination dropdown
              if (_destinations.isNotEmpty)
                Padding(
                  padding: const EdgeInsets.only(bottom: 12.0),
                  child: DropdownButtonFormField<String>(
                    value: _selectedDestination,
                    items: _destinations
                        .map((d) =>
                            DropdownMenuItem(value: d, child: Text(d)))
                        .toList(),
                    onChanged: (val) {
                      setState(() => _selectedDestination = val);
                      _fetchFareData();
                    },
                    decoration: InputDecoration(
                      hintText: "Filter by Destination",
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                      contentPadding: const EdgeInsets.symmetric(
                          horizontal: 12, vertical: 8),
                    ),
                  ),
                ),

              // DataTable
              Expanded(
                child: _filteredFares.isEmpty
                    ? const Center(
                        child: Text("No fares found.",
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
                              DataColumn(label: Text("Destination")),
                              DataColumn(label: Text("Category")),
                              DataColumn(label: Text("Fare")),
                            ],
                            rows: _filteredFares.map((f) {
                              return DataRow(cells: [
                                DataCell(Text(f['destination'] ?? '')),
                                DataCell(Text(f['category'] ?? '')),
                                DataCell(Text(f['fare']?.toString() ?? '0')),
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
