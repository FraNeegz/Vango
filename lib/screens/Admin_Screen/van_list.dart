import 'package:flutter/material.dart';
import 'package:vangowebsite/service/admin_service/terminal_service.dart';
import 'package:vangowebsite/service/manager_service/van_service.dart';


const Color colorEmerald = Color(0xFF1F7895);
const Color colorBlue = Color(0xFF1D84B5);
const Color colorLightBlue = Color(0xFFE9F1F7);

class VanList extends StatefulWidget {
  final String searchQuery;

  const VanList({super.key, required this.searchQuery});

  @override
  State<VanList> createState() => _VanListState();
}

class _VanListState extends State<VanList> {
  List<Map<String, dynamic>> _vans = [];
  List<Map<String, dynamic>> _filteredVans = [];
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
  void didUpdateWidget(covariant VanList oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.searchQuery != widget.searchQuery) {
      _applyFilters();
    }
  }

  Future<void> _fetchTerminals() async {
    try {
      final terminalsRaw = await TerminalService.getAllTerminals();
      final terminals = terminalsRaw
          .map<Map<String, dynamic>>((t) => Map<String, dynamic>.from(t))
          .toList();

      setState(() {
        _terminals = terminals;
        if (_terminals.isNotEmpty) {
          _selectedTerminalId =
              int.tryParse(_terminals.first['terminalId'].toString());
        }
      });
      _fetchVans();
    } catch (e) {
      setState(() => _loading = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Error fetching terminals: $e")),
      );
    }
  }

  Future<void> _fetchVans() async {
    setState(() => _loading = true);
    try {
      final vansRaw =
          await VanService.fetchVans(terminalId: _selectedTerminalId);
      final vans =
          vansRaw.map<Map<String, dynamic>>((v) => Map<String, dynamic>.from(v)).toList();

      if (!mounted) return;
      setState(() {
        _vans = vans;
        _filteredVans = vans;
      });
      _applyFilters();
    } catch (e) {
      if (!mounted) return;
      setState(() => _loading = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Error fetching vans: $e")),
      );
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  void _applyFilters() {
    final query = widget.searchQuery.toLowerCase();
    setState(() {
      _filteredVans = _vans.where((v) {
        final matchTerminal = _selectedTerminalId == null ||
            v['terminalId'] == _selectedTerminalId;
        final matchSearch =
            (v['vanId']?.toString().toLowerCase() ?? '').contains(query) ||
            (v['plateNum']?.toString().toLowerCase() ?? '').contains(query) ||
            (v['cooperative']?.toString().toLowerCase() ?? '').contains(query) ||
            (v['terminalName']?.toString().toLowerCase() ?? '').contains(query) ||
            (v['status']?.toString().toLowerCase() ?? '').contains(query);
        return matchTerminal && matchSearch;
      }).toList();
    });
  }

  String _fileUrl(String? filename) {
    if (filename == null || filename.isEmpty) return '';
    return "$_uploadsBaseUrl$filename";
  }

  @override
  Widget build(BuildContext context) {
    return _loading
        ? const Center(child: CircularProgressIndicator(color: colorBlue))
        : Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Terminal filter dropdown
              if (_terminals.isNotEmpty)
                Padding(
                  padding: const EdgeInsets.only(bottom: 12.0),
                  child: DropdownButtonFormField<int>(
                    value: _selectedTerminalId,
                    items: _terminals
                        .map((t) => DropdownMenuItem<int>(
                              value: int.tryParse(t['terminalId'].toString()),
                              child: Text(t['terminalName'] ?? ''),
                            ))
                        .toList(),
                    onChanged: (val) {
                      setState(() => _selectedTerminalId = val);
                      _fetchVans();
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

              // DataTable of vans
              Expanded(
                child: _filteredVans.isEmpty
                    ? const Center(
                        child: Text("No vans found.",
                            style: TextStyle(color: colorBlue)),
                      )
                    : Card(
                        elevation: 2,
                        child: SingleChildScrollView(
                          scrollDirection: Axis.vertical,
                          child: DataTable(
                            columnSpacing: 16,
                            horizontalMargin: 12,
                            columns: const [
                              DataColumn(label: Text("ID")),
                              DataColumn(label: Text("Plate Number")),
                              DataColumn(label: Text("Cooperative")),
                              DataColumn(label: Text("Terminal")),
                              DataColumn(label: Text("Quantity")),
                              DataColumn(label: Text("Status")),
                              DataColumn(label: Text("OR")),
                              DataColumn(label: Text("CR")),
                            ],
                            rows: _filteredVans.map((v) {
                              return DataRow(cells: [
                                DataCell(Text(v['vanId'].toString())),
                                DataCell(Text(v['plateNum'] ?? '')),
                                DataCell(Text(v['cooperative'] ?? '')),
                                DataCell(Text(v['terminalName'] ?? 'N/A')),
                                DataCell(Text(v['quantity']?.toString() ?? '0')),
                                DataCell(Text(v['status'] ?? 'Inactive')),
                                DataCell(_fileUrl(v['ORNum']) != ''
                                    ? InkWell(
                                        onTap: () {
                                          showDialog(
                                            context: context,
                                            builder: (_) => Dialog(
                                              child: InteractiveViewer(
                                                minScale: 0.5,
                                                maxScale: 3.0,
                                                child: Image.network(
                                                  _fileUrl(v['ORNum']),
                                                  fit: BoxFit.contain,
                                                  errorBuilder: (c, e, s) =>
                                                      const Padding(
                                                    padding:
                                                        EdgeInsets.all(16.0),
                                                    child: Text(
                                                        "OR image unavailable"),
                                                  ),
                                                ),
                                              ),
                                            ),
                                          );
                                        },
                                        child: const Icon(Icons.image,
                                            color: colorBlue),
                                      )
                                    : const Text("N/A")),
                                DataCell(_fileUrl(v['CRNum']) != ''
                                    ? InkWell(
                                        onTap: () {
                                          showDialog(
                                            context: context,
                                            builder: (_) => Dialog(
                                              child: InteractiveViewer(
                                                minScale: 0.5,
                                                maxScale: 3.0,
                                                child: Image.network(
                                                  _fileUrl(v['CRNum']),
                                                  fit: BoxFit.contain,
                                                  errorBuilder: (c, e, s) =>
                                                      const Padding(
                                                    padding:
                                                        EdgeInsets.all(16.0),
                                                    child: Text(
                                                        "CR image unavailable"),
                                                  ),
                                                ),
                                              ),
                                            ),
                                          );
                                        },
                                        child: const Icon(Icons.image,
                                            color: colorBlue),
                                      )
                                    : const Text("N/A")),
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
