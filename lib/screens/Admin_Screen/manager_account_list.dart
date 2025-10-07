import 'package:flutter/material.dart';
import 'package:vangowebsite/service/admin_service/manager_service_list.dart';

const Color colorEmerald = Color(0xFF1F7895);
const Color colorBlue = Color(0xFF1D84B5);
const Color colorLightBlue = Color(0xFFE9F1F7);

class ManagerAccountList extends StatefulWidget {
  final String searchQuery;

  const ManagerAccountList({super.key, required this.searchQuery});

  @override
  State<ManagerAccountList> createState() => _ManagerAccountListState();
}

class _ManagerAccountListState extends State<ManagerAccountList> {
  List<Map<String, dynamic>> _managers = [];
  List<Map<String, dynamic>> _filteredManagers = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _fetchManagers();
  }

  @override
  void didUpdateWidget(covariant ManagerAccountList oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.searchQuery != widget.searchQuery) {
      _filter(widget.searchQuery);
    }
  }

  Future<void> _fetchManagers() async {
    setState(() => _loading = true);
    try {
      final managers = await ManagerService.getManagers();
      if (!mounted) return;
      setState(() {
        _managers = managers;
        _filteredManagers = managers;
      });
      _filter(widget.searchQuery);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Error fetching managers: $e")),
      );
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  void _filter(String query) {
    final lower = query.toLowerCase();
    setState(() {
      _filteredManagers = _managers.where((m) {
        return (m['username']?.toString().toLowerCase() ?? '').contains(lower) ||
            (m['firstname']?.toString().toLowerCase() ?? '').contains(lower) ||
            (m['middlename']?.toString().toLowerCase() ?? '').contains(lower) ||
            (m['lastname']?.toString().toLowerCase() ?? '').contains(lower) ||
            (m['role']?.toString().toLowerCase() ?? '').contains(lower) ||
            (m['gender']?.toString().toLowerCase() ?? '').contains(lower) ||
            (m['terminal']?.toString().toLowerCase() ?? '').contains(lower) ||
            (m['status']?.toString().toLowerCase() ?? '').contains(lower);
      }).toList();
    });
  }

  @override
  Widget build(BuildContext context) {
    return _loading
        ? const Center(child: CircularProgressIndicator(color: colorBlue))
        : _filteredManagers.isEmpty
            ? const Center(
                child: Text("No managers found.",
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
                      DataColumn(label: Text("Username")),
                      DataColumn(label: Text("Full Name")),
                      DataColumn(label: Text("Role")),
                      DataColumn(label: Text("Gender")),
                      DataColumn(label: Text("Terminal")),
                      DataColumn(label: Text("Status")),
                    ],
                    rows: _filteredManagers.map((m) {
                      return DataRow(cells: [
                        DataCell(Text(m['username'] ?? '')),
                        DataCell(Text(
                          "${m['firstname'] ?? ''} "
                          "${m['middlename'] ?? ''} "
                          "${m['lastname'] ?? ''}",
                        )),
                        DataCell(Text(m['role'] ?? 'N/A')),
                        DataCell(Text(m['gender'] ?? 'N/A')),
                        DataCell(Text(m['terminal'] ?? 'N/A')),
                        DataCell(Text(m['status'] ?? 'Inactive')),
                      ]);
                    }).toList(),
                  ),
                ),
              );
  }
}
