import 'package:flutter/material.dart';
import 'package:vangowebsite/service/manager_service/dispatcher_service.dart';

const Color colorEmerald = Color(0xFF1F7895);
const Color colorBlue = Color(0xFF1D84B5);
const Color colorLightBlue = Color(0xFFE9F1F7);

class DispatcherManagementList extends StatefulWidget {
  final int terminalId;
  final String? terminalName;
  final String searchQuery; // ✅ accept query from dashboard

  const DispatcherManagementList({
    super.key,
    required this.terminalId,
    this.terminalName,
    required this.searchQuery,
  });

  @override
  State<DispatcherManagementList> createState() =>
      _DispatcherManagementListState();
}

class _DispatcherManagementListState extends State<DispatcherManagementList> {
  List<Map<String, dynamic>> _dispatchers = [];
  List<Map<String, dynamic>> _filteredDispatchers = [];
  bool _isLoading = true;
  String? _terminalName;

  @override
  void initState() {
    super.initState();
    _terminalName = widget.terminalName;
    _fetchDispatchers();
  }

  @override
  void didUpdateWidget(covariant DispatcherManagementList oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.searchQuery != widget.searchQuery) {
      _filter(widget.searchQuery);
    }
  }

  Future<void> _fetchDispatchers() async {
    setState(() => _isLoading = true);

    try {
      print("➡️ Fetching dispatchers for terminalId=${widget.terminalId}");
      final dispatchers =
          await DispatcherService.getDispatchersByTerminal(widget.terminalId);

      setState(() {
        _dispatchers = dispatchers;
        _filteredDispatchers = dispatchers;
        if (_dispatchers.isNotEmpty) {
          _terminalName = _dispatchers[0]['terminalName'];
        }
      });
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error fetching dispatchers: $e')),
        );
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  void _filter(String query) {
    final lower = query.toLowerCase();
    setState(() {
      _filteredDispatchers = _dispatchers.where((d) {
        return (d['dispatcherId']?.toString().toLowerCase() ?? '').contains(lower) ||
            (d['firstname']?.toString().toLowerCase() ?? '').contains(lower) ||
            (d['lastname']?.toString().toLowerCase() ?? '').contains(lower) ||
            (d['username']?.toString().toLowerCase() ?? '').contains(lower) ||
            (d['status']?.toString().toLowerCase() ?? '').contains(lower) ||
            (d['terminalName']?.toString().toLowerCase() ?? '').contains(lower);
      }).toList();
    });
  }

  Future<void> _toggleStatus(Map<String, dynamic> dispatcher, bool newValue) async {
    final int id = int.tryParse(dispatcher['dispatcherId'].toString()) ?? 0;
    if (id == 0) return;

    final oldStatus = dispatcher['status'];
    final newStatus = newValue ? "Active" : "Inactive";

    setState(() {
      dispatcher['status'] = newStatus;
    });

    try {
      final response = await DispatcherService.updateDispatcherStatus(
        dispatcherId: id,
        status: newStatus,
      );
      if (response['success'] != true) {
        throw Exception("Failed to update on server");
      }
    } catch (e) {
      if (mounted) {
        setState(() => dispatcher['status'] = oldStatus);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error updating status: $e')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return _isLoading
        ? const Center(child: CircularProgressIndicator())
        : Card(
            elevation: 2,
            child: SingleChildScrollView(
              scrollDirection: Axis.vertical,
              child: DataTable(
                columnSpacing: 25,
                horizontalMargin: 16,
                columns: const [
                  DataColumn(label: Text("ID")),
                  DataColumn(label: Text("Name")),
                  DataColumn(label: Text("Username")),
                  DataColumn(label: Text("Terminal")),
                  DataColumn(label: Text("Status")),
                  DataColumn(label: Text("Action")),
                ],
                rows: _filteredDispatchers.map((d) {
                  final fullName =
                      "${d['firstname'] ?? ''} ${d['lastname'] ?? ''}";
                  final status = (d['status'] ?? 'Inactive').toString();
                  final active = status.toLowerCase() == 'active';

                  return DataRow(cells: [
                    DataCell(Text(d['dispatcherId'].toString())),
                    DataCell(Text(fullName)),
                    DataCell(Text(d['username'] ?? '')),
                    DataCell(
                        Text(d['terminalName'] ?? _terminalName ?? "Unknown")),
                    DataCell(Text(status)),
                    DataCell(
                      Switch(
                        value: active,
                        activeColor: colorBlue,
                        onChanged: (val) => _toggleStatus(d, val),
                      ),
                    ),
                  ]);
                }).toList(),
              ),
            ),
          );
  }
}
