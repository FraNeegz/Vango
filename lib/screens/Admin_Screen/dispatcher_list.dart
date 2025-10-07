import 'package:flutter/material.dart';
import 'package:vangowebsite/service/manager_service/dispatcher_service.dart';

const Color colorEmerald = Color(0xFF1F7895);
const Color colorBlue = Color(0xFF1D84B5);
const Color colorLightBlue = Color(0xFFE9F1F7);

class DispatcherList extends StatefulWidget {
  final String searchQuery;

  const DispatcherList({super.key, required this.searchQuery});

  @override
  State<DispatcherList> createState() => _DispatcherListState();
}

class _DispatcherListState extends State<DispatcherList> {
  List<Map<String, dynamic>> _dispatchers = [];
  List<Map<String, dynamic>> _filteredDispatchers = [];
  List<String> _terminals = [];
  String? _selectedTerminal;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _fetchDispatchers();
  }

  @override
  void didUpdateWidget(covariant DispatcherList oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.searchQuery != widget.searchQuery) {
      _applyFilters();
    }
  }

  Future<void> _fetchDispatchers() async {
    setState(() => _loading = true);
    try {
      final dispatchers = await DispatcherService.getDispatchers();
      final terminals = dispatchers
          .map((d) => (d['terminal'] ?? 'N/A').toString())
          .toSet()
          .toList();

      if (!mounted) return;
      setState(() {
        _dispatchers = dispatchers;
        _terminals = ["All Terminals", ...terminals];
        _filteredDispatchers = dispatchers;
        _loading = false;
      });
      _applyFilters();
    } catch (e) {
      if (!mounted) return;
      setState(() => _loading = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Error fetching dispatchers: $e")),
      );
    }
  }

  void _applyFilters() {
    final query = widget.searchQuery.toLowerCase();
    setState(() {
      _filteredDispatchers = _dispatchers.where((d) {
        final matchTerminal = _selectedTerminal == null ||
            _selectedTerminal == "All Terminals" ||
            (d['terminal'] ?? 'N/A') == _selectedTerminal;
        final matchSearch =
            (d['username']?.toString().toLowerCase() ?? '').contains(query) ||
            (d['firstname']?.toString().toLowerCase() ?? '').contains(query) ||
            (d['lastname']?.toString().toLowerCase() ?? '').contains(query) ||
            (d['terminal']?.toString().toLowerCase() ?? '').contains(query) ||
            (d['status']?.toString().toLowerCase() ?? '').contains(query);

        return matchTerminal && matchSearch;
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
              if (_terminals.isNotEmpty)
                Padding(
                  padding: const EdgeInsets.only(bottom: 12.0),
                  child: DropdownButtonFormField<String>(
                    value: _selectedTerminal,
                    hint: const Text("Filter by Terminal"),
                    items: _terminals
                        .map((t) =>
                            DropdownMenuItem(value: t, child: Text(t)))
                        .toList(),
                    onChanged: (val) {
                      setState(() => _selectedTerminal = val);
                      _applyFilters();
                    },
                    decoration: InputDecoration(
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                      contentPadding: const EdgeInsets.symmetric(
                          horizontal: 12, vertical: 8),
                    ),
                  ),
                ),
              Expanded(
                child: _filteredDispatchers.isEmpty
                    ? const Center(
                        child: Text("No dispatchers found.",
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
                              DataColumn(label: Text("Name")),
                              DataColumn(label: Text("Terminal")),
                              DataColumn(label: Text("Status")),
                            ],
                            rows: _filteredDispatchers.map((d) {
                              return DataRow(cells: [
                                DataCell(Text(d['username'] ?? '')),
                                DataCell(Text(
                                  "${d['firstname'] ?? ''} ${d['lastname'] ?? ''}",
                                )),
                                DataCell(Text(d['terminal'] ?? 'N/A')),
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
