import 'package:flutter/material.dart';
import 'package:vangowebsite/service/admin_service/cooperative_service.dart';


// Color palette
const Color colorEmerald = Color(0xFF1F7895);
const Color colorBlue = Color(0xFF1D84B5);
const Color colorLightBlue = Color(0xFFE9F1F7);

class CooperativeList extends StatefulWidget {
  final String searchQuery;

  const CooperativeList({super.key, required this.searchQuery});

  @override
  State<CooperativeList> createState() => _CooperativeListState();
}

class _CooperativeListState extends State<CooperativeList> {
  List<Map<String, dynamic>> _cooperatives = [];
  List<Map<String, dynamic>> _filteredCooperatives = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _fetchCooperatives();
  }

  @override
  void didUpdateWidget(covariant CooperativeList oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.searchQuery != widget.searchQuery) {
      _applyFilters();
    }
  }

  Future<void> _fetchCooperatives() async {
    try {
      final cooperatives = await CooperativeService.getCooperatives();
      if (!mounted) return;
      setState(() {
        _cooperatives = cooperatives;
        _filteredCooperatives = cooperatives;
        _loading = false;
      });
      _applyFilters();
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _cooperatives = [];
        _filteredCooperatives = [];
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Error fetching cooperatives: $e")),
      );
    }
  }

  void _applyFilters() {
    final query = widget.searchQuery.toLowerCase();
    setState(() {
      _filteredCooperatives = _cooperatives.where((c) {
        return (c['cooperativeId']?.toString().toLowerCase() ?? '')
                .contains(query) ||
            (c['name']?.toString().toLowerCase() ?? '').contains(query) ||
            (c['address']?.toString().toLowerCase() ?? '').contains(query) ||
            (c['status']?.toString().toLowerCase() ?? '').contains(query);
      }).toList();
    });
  }

  @override
  Widget build(BuildContext context) {
    return _loading
        ? const Center(child: CircularProgressIndicator(color: colorBlue))
        : _filteredCooperatives.isEmpty
            ? const Center(
                child: Text("No cooperatives found.",
                    style: TextStyle(color: colorBlue)))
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
                      DataColumn(label: Text("Status")),
                    ],
                    rows: _filteredCooperatives.map((c) {
                      return DataRow(cells: [
                        DataCell(Text(c['cooperativeId'].toString())),
                        DataCell(Text(c['name'] ?? '')),
                        DataCell(Text(c['address'] ?? '')),
                        DataCell(Text(c['status'] ?? '')),
                      ]);
                    }).toList(),
                  ),
                ),
              );
  }
}
