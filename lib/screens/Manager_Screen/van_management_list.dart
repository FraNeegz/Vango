import 'package:flutter/material.dart';
import 'package:vangowebsite/service/manager_service/van_service.dart';

const Color colorEmerald = Color(0xFF1F7895);
const Color colorBlue = Color(0xFF1D84B5);
const Color colorLightBlue = Color(0xFFE9F1F7);

class VanManagementList extends StatefulWidget {
  final int terminalId;
  final String terminalName;
  final String searchQuery;

  const VanManagementList({
    super.key,
    required this.terminalId,
    required this.terminalName,
    required this.searchQuery,
  });

  @override
  State<VanManagementList> createState() => _VanManagementListState();
}

class _VanManagementListState extends State<VanManagementList> {
  List<Map<String, dynamic>> _vans = [];
  List<Map<String, dynamic>> _filteredVans = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _fetchVans();
  }

  @override
  void didUpdateWidget(covariant VanManagementList oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.searchQuery != widget.searchQuery) {
      _filter(widget.searchQuery);
    }
  }

  /// 🔹 Fetch vans from API using VanService
  Future<void> _fetchVans() async {
    setState(() => _loading = true);
    try {
      final vans = await VanService.fetchVans(terminalId: widget.terminalId);
      if (!mounted) return;
      setState(() {
        _vans = vans;
        _filteredVans = vans;
        _filter(widget.searchQuery); // apply search filter if exists
      });
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Error fetching vans: $e")),
      );
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  /// 🔹 Filter list locally
  void _filter(String query) {
    final lower = query.toLowerCase();
    setState(() {
      _filteredVans = _vans.where((v) {
        return (v['vanId']?.toString().toLowerCase() ?? '').contains(lower) ||
            (v['plateNum']?.toString().toLowerCase() ?? '').contains(lower) ||
            (v['cooperative']?.toString().toLowerCase() ?? '').contains(lower) ||
            (v['terminalName']?.toString().toLowerCase() ?? '').contains(lower) ||
            (v['status']?.toString().toLowerCase() ?? '').contains(lower) ||
            (v['quantity']?.toString().toLowerCase() ?? '').contains(lower);
      }).toList();
    });
  }

  /// 🔹 Toggle van status via VanService
  Future<void> _toggleStatus(Map<String, dynamic> van, bool active) async {
    final id = int.tryParse(van['vanId']?.toString() ?? '') ?? 0;
    if (id == 0) return;

    final prev = van['status']?.toString() ?? 'Inactive';
    setState(() => van['status'] = active ? 'Active' : 'Inactive');

    try {
      final ok = await VanService.setVanStatus(vanId: id, active: active);
      if (!ok) throw Exception("Server returned failure");
    } catch (e) {
      if (!mounted) return;
      setState(() => van['status'] = prev);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Failed to update status: $e")),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return _loading
        ? const Center(child: CircularProgressIndicator(color: colorBlue))
        : _filteredVans.isEmpty
            ? const Center(
                child: Text(
                  "No vans found.",
                  style: TextStyle(color: colorBlue),
                ),
              )
            : Card(
                elevation: 2,
                child: SingleChildScrollView(
                  scrollDirection: Axis.vertical,
                  child: DataTable(
                    columnSpacing: 25,
                    horizontalMargin: 16,
                    columns: const [
                      DataColumn(label: Text("ID")),
                      DataColumn(label: Text("Plate Number")),
                      DataColumn(label: Text("Cooperative")),
                      DataColumn(label: Text("Terminal")),
                      DataColumn(label: Text("Quantity")),
                      DataColumn(label: Text("Status")),
                      DataColumn(label: Text("Action")),
                    ],
                    rows: _filteredVans.map((v) {
                      final status = (v['status'] ?? 'Inactive').toString();
                      final active = status.toLowerCase() == 'active';

                      return DataRow(cells: [
                        DataCell(Text(v['vanId'].toString())),
                        DataCell(Text(v['plateNum'] ?? '')),
                        DataCell(Text(v['cooperative'] ?? '')),
                        DataCell(Text(v['terminalName'] ?? widget.terminalName)),
                        DataCell(Text(v['quantity']?.toString() ?? '0')),
                        DataCell(Text(status)),
                        DataCell(
                          Switch(
                            value: active,
                            activeColor: colorBlue,
                            onChanged: (val) => _toggleStatus(v, val),
                          ),
                        ),
                      ]);
                    }).toList(),
                  ),
                ),
              );
  }
}
