import 'package:flutter/material.dart';
import 'package:vangowebsite/service/admin_service/commuter_service.dart';


// Color palette
const Color colorEmerald = Color(0xFF1F7895);
const Color colorBlue = Color(0xFF1D84B5);
const Color colorLightBlue = Color(0xFFE9F1F7);

class CommuterList extends StatefulWidget {
  final String searchQuery;

  const CommuterList({super.key, required this.searchQuery});

  @override
  State<CommuterList> createState() => _CommuterListState();
}

class _CommuterListState extends State<CommuterList> {
  List<Map<String, dynamic>> _commuters = [];
  List<Map<String, dynamic>> _filteredCommuters = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _fetchCommuters();
  }

  @override
  void didUpdateWidget(covariant CommuterList oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.searchQuery != widget.searchQuery) {
      _applyFilters();
    }
  }

  Future<void> _fetchCommuters() async {
    try {
      final commuters = await CommuterService.getCommuters();
      if (!mounted) return;
      setState(() {
        _commuters = commuters;
        _filteredCommuters = commuters;
        _loading = false;
      });
      _applyFilters();
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _commuters = [];
        _filteredCommuters = [];
        _loading = false;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Error fetching commuters: $e")),
      );
    }
  }

  void _applyFilters() {
    final query = widget.searchQuery.toLowerCase();
    setState(() {
      _filteredCommuters = _commuters.where((c) {
        return (c['firstname']?.toString().toLowerCase() ?? '').contains(query) ||
            (c['lastname']?.toString().toLowerCase() ?? '').contains(query) ||
            (c['username']?.toString().toLowerCase() ?? '').contains(query) ||
            (c['gender']?.toString().toLowerCase() ?? '').contains(query) ||
            (c['status']?.toString().toLowerCase() ?? '').contains(query);
      }).toList();
    });
  }

  @override
  Widget build(BuildContext context) {
    return _loading
        ? const Center(child: CircularProgressIndicator(color: colorBlue))
        : _filteredCommuters.isEmpty
            ? const Center(
                child: Text("No commuters found.",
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
                      DataColumn(label: Text("Gender")),
                      DataColumn(label: Text("Status")),
                    ],
                    rows: _filteredCommuters.map((c) {
                      return DataRow(cells: [
                        DataCell(Text("${c['firstname']} ${c['lastname']}")),
                        DataCell(Text(c['username'] ?? '')),
                        DataCell(Text(c['gender'] ?? '')),
                        DataCell(Text(c['status'] ?? 'Inactive')),
                      ]);
                    }).toList(),
                  ),
                ),
              );
  }
}
