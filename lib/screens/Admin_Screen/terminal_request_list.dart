import 'package:flutter/material.dart';
import 'package:vangowebsite/service/admin_service/terminal_request_service.dart';

const Color colorEmerald = Color(0xFF1F7895);
const Color colorBlue = Color(0xFF1D84B5);
const Color colorLightBlue = Color(0xFFE9F1F7);

class TerminalRequestList extends StatefulWidget {
  final String searchQuery;
  const TerminalRequestList({super.key, required this.searchQuery});

  @override
  State<TerminalRequestList> createState() => _TerminalRequestListState();
}

class _TerminalRequestListState extends State<TerminalRequestList> {
  final TerminalRequestsService _service =
      TerminalRequestsService(baseUrl: "https://vangoph.com/api");

  List<Map<String, dynamic>> _requests = [];
  List<Map<String, dynamic>> _filteredRequests = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _fetchRequests();
  }

  Future<void> _fetchRequests() async {
    setState(() => _loading = true);
    try {
      final requests = await _service.getPendingRequests();
      if (!mounted) return;
      setState(() {
        _requests = requests;
        _filter(widget.searchQuery);
      });
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Error loading requests: $e")),
      );
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  void _filter(String query) {
    final lower = query.toLowerCase();
    setState(() {
      _filteredRequests = _requests.where((r) {
        return (r['requestId']?.toString().toLowerCase() ?? '').contains(lower) ||
            (r['terminalName']?.toString().toLowerCase() ?? '').contains(lower) ||
            (r['username']?.toString().toLowerCase() ?? '').contains(lower) ||
            (r['firstname']?.toString().toLowerCase() ?? '').contains(lower) ||
            (r['lastname']?.toString().toLowerCase() ?? '').contains(lower) ||
            (r['status']?.toString().toLowerCase() ?? '').contains(lower);
      }).toList();
    });
  }

  Future<void> _handleRequest(int requestId, bool isAccepted) async {
    try {
      await _service.handleRequest(requestId, isAccepted);
      _fetchRequests();
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Error updating request: $e")),
      );
    }
  }

  @override
  void didUpdateWidget(covariant TerminalRequestList oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.searchQuery != widget.searchQuery) {
      _filter(widget.searchQuery);
    }
  }

  @override
  Widget build(BuildContext context) {
    return _loading
        ? const Center(child: CircularProgressIndicator(color: colorBlue))
        : _filteredRequests.isEmpty
            ? const Center(
                child: Text("No pending requests.",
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
                      DataColumn(label: Text("Terminal")),
                      DataColumn(label: Text("Manager Username")),
                      DataColumn(label: Text("Name")),
                      DataColumn(label: Text("Status")),
                      DataColumn(label: Text("Action")),
                    ],
                    rows: _filteredRequests.map((r) {
                      final fullName =
                          "${r['firstname'] ?? ''} ${r['middlename'] ?? ''} ${r['lastname'] ?? ''}";
                      final status = (r['status'] ?? 'pending').toString();

                      return DataRow(cells: [
                        DataCell(Text(r['id'].toString())),
                        DataCell(Text(r['terminalName'] ?? '')),
                        DataCell(Text(r['username'] ?? '')),
                        DataCell(Text(fullName.trim())),
                        DataCell(Text(status)),
                        DataCell(
                          status.toLowerCase() == 'pending'
                              ? Row(
                                  children: [
                                    IconButton(
                                      icon: const Icon(Icons.check,
                                          color: Colors.green),
                                      onPressed: () => _handleRequest(
                                          r['id'], true),
                                    ),
                                    IconButton(
                                      icon: const Icon(Icons.close,
                                          color: Colors.red),
                                      onPressed: () => _handleRequest(
                                          r['id'], false),
                                    ),
                                  ],
                                )
                              : Text(
                                  status == 'accepted'
                                      ? 'Accepted'
                                      : 'Denied',
                                  style: TextStyle(
                                    color: status == 'accepted'
                                        ? Colors.green
                                        : Colors.red,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                        ),
                      ]);
                    }).toList(),
                  ),
                ),
              );
  }
}
