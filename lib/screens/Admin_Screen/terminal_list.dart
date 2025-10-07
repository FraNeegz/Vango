import 'package:flutter/material.dart';
import 'package:vangowebsite/service/admin_service/terminal_service.dart';

const Color colorEmerald = Color(0xFF1F7895);
const Color colorBlue = Color(0xFF1D84B5);
const Color colorLightBlue = Color(0xFFE9F1F7);

class TerminalList extends StatefulWidget {
  final String searchQuery;

  const TerminalList({super.key, required this.searchQuery});

  @override
  State<TerminalList> createState() => _TerminalListState();
}

class _TerminalListState extends State<TerminalList> {
  List<Map<String, dynamic>> _terminals = [];
  List<Map<String, dynamic>> _filteredTerminals = [];
  bool _loading = true;

  static const String _uploadsBaseUrl = 'https://vangoph.com/api/uploads/';

  @override
  void initState() {
    super.initState();
    _fetchTerminals();
  }

  @override
  void didUpdateWidget(covariant TerminalList oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.searchQuery != widget.searchQuery) {
      _filter(widget.searchQuery);
    }
  }

  Future<void> _fetchTerminals() async {
    setState(() => _loading = true);
    try {
      final terminals = await TerminalService.getAllTerminals();
      if (!mounted) return;
      setState(() {
        _terminals = terminals;
        _filteredTerminals = terminals;
      });
      _filter(widget.searchQuery);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Error fetching terminals: $e")),
      );
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  void _filter(String query) {
    final lower = query.toLowerCase();
    setState(() {
      _filteredTerminals = _terminals.where((t) {
        return (t['terminalId']?.toString().toLowerCase() ?? '').contains(lower) ||
            (t['terminalName']?.toString().toLowerCase() ?? '').contains(lower) ||
            (t['address']?.toString().toLowerCase() ?? '').contains(lower) ||
            (t['status']?.toString().toLowerCase() ?? '').contains(lower);
      }).toList();
    });
  }

  String _permitUrl(String? filename) {
    if (filename == null || filename.isEmpty) return '';
    return '$_uploadsBaseUrl$filename';
  }

  Future<void> _toggleStatus(Map<String, dynamic> terminal, bool active) async {
    final int id = int.tryParse(terminal['terminalId'].toString()) ?? 0;
    if (id == 0) return;

    final oldStatus = terminal['status'];
    final newStatus = active ? "Active" : "Inactive";

    setState(() => terminal['status'] = newStatus);

    try {
      final response = await TerminalService.updateTerminalStatus(
        terminalId: id,
        status: newStatus,
      );

      if (response['success'] != true) {
        throw Exception(response['message'] ?? "Server rejected update");
      }
    } catch (e) {
      if (!mounted) return;
      setState(() => terminal['status'] = oldStatus); // rollback
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Failed to update status: $e")),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return _loading
        ? const Center(child: CircularProgressIndicator(color: colorBlue))
        : _filteredTerminals.isEmpty
            ? const Center(
                child: Text("No terminals found.",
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
                      DataColumn(label: Text("ID")),
                      DataColumn(label: Text("Name")),
                      DataColumn(label: Text("Address")),
                      DataColumn(label: Text("Business Permit")),
                      DataColumn(label: Text("Status")),
                      DataColumn(label: Text("Action")),
                    ],
                    rows: _filteredTerminals.map((t) {
                      final status = (t['status'] ?? 'Inactive').toString();
                      final active = status.toLowerCase() == 'active';
                      final imgUrl = _permitUrl(t['businessPermitNum'] ?? '');

                      return DataRow(cells: [
                        DataCell(Text(t['terminalId'].toString())),
                        DataCell(Text(t['terminalName'] ?? '')),
                        DataCell(Text(t['address'] ?? '')),
                        DataCell(
                          imgUrl.isNotEmpty
                              ? InkWell(
                                  onTap: () {
                                    showDialog(
                                      context: context,
                                      builder: (_) => Dialog(
                                        child: InteractiveViewer(
                                          minScale: 0.5,
                                          maxScale: 3.0,
                                          child: Image.network(
                                            imgUrl,
                                            fit: BoxFit.contain,
                                            errorBuilder: (c, e, s) =>
                                                const Padding(
                                              padding: EdgeInsets.all(16.0),
                                              child: Text("Image unavailable"),
                                            ),
                                          ),
                                        ),
                                      ),
                                    );
                                  },
                                  child: const Icon(Icons.image,
                                      color: colorBlue),
                                )
                              : const Text("N/A"),
                        ),
                        DataCell(Text(status)),
                        DataCell(
                          Switch(
                            value: active,
                            activeColor: colorBlue,
                            onChanged: (val) => _toggleStatus(t, val),
                          ),
                        ),
                      ]);
                    }).toList(),
                  ),
                ),
              );
  }
}
