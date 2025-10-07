import 'package:flutter/material.dart';
import 'package:vangowebsite/service/admin_service/report_service.dart';

// Color palette
const Color colorEmerald = Color(0xFF1F7895);
const Color colorBlue = Color(0xFF1D84B5);
const Color colorLightBlue = Color(0xFFE9F1F7);

class ReportList extends StatefulWidget {
  final String searchQuery;

  const ReportList({super.key, required this.searchQuery});

  @override
  State<ReportList> createState() => _ReportListState();
}

class _ReportListState extends State<ReportList> {
  List<Map<String, dynamic>> _reports = [];
  List<Map<String, dynamic>> _filteredReports = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _fetchReports();
  }

  @override
  void didUpdateWidget(covariant ReportList oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.searchQuery != widget.searchQuery) {
      _applyFilters();
    }
  }

  Future<void> _fetchReports() async {
    try {
      final categorized = await ReportService.getReports();

      // Flatten nested {terminal -> date -> records} into a flat list
      final List<Map<String, dynamic>> flat = [];
      categorized.forEach((terminal, dates) {
        (dates as Map).forEach((date, records) {
          for (final record in records) {
            flat.add({
              "terminal": terminal,
              "date": date,
              ...record,
            });
          }
        });
      });

      if (!mounted) return;
      setState(() {
        _reports = flat;
        _filteredReports = flat;
        _loading = false;
      });
      _applyFilters();
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _reports = [];
        _filteredReports = [];
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Error fetching reports: $e")),
      );
    }
  }

  void _applyFilters() {
    final query = widget.searchQuery.toLowerCase();
    setState(() {
      _filteredReports = _reports.where((r) {
        return (r['terminal']?.toString().toLowerCase() ?? '').contains(query) ||
            (r['date']?.toString().toLowerCase() ?? '').contains(query) ||
            (r['type']?.toString().toLowerCase() ?? '').contains(query) ||
            (r['status']?.toString().toLowerCase() ?? '').contains(query) ||
            (r['destination']?.toString().toLowerCase() ?? '').contains(query) ||
            (r['customerName']?.toString().toLowerCase() ?? '').contains(query) ||
            (r['ticketNum']?.toString().toLowerCase() ?? '').contains(query) ||
            (r['item']?.toString().toLowerCase() ?? '').contains(query);
      }).toList();
    });
  }

  @override
  Widget build(BuildContext context) {
    return _loading
        ? const Center(child: CircularProgressIndicator(color: colorBlue))
        : _filteredReports.isEmpty
            ? const Center(
                child: Text("No reports found.",
                    style: TextStyle(color: colorBlue)))
            : Card(
                elevation: 2,
                child: SingleChildScrollView(
                  scrollDirection: Axis.vertical,
                  child: DataTable(
                    columnSpacing: 20,
                    horizontalMargin: 16,
                    columns: const [
                      DataColumn(label: Text("Date")),
                      DataColumn(label: Text("Terminal")),
                      DataColumn(label: Text("Type")),
                      DataColumn(label: Text("Details")),
                      DataColumn(label: Text("Status")),
                    ],
                    rows: _filteredReports.map((r) {
                      final type = r['type'] ?? 'N/A';
                      String details = "";

                      if (type == 'cargo') {
                        details =
                            "Item: ${r['item']}, Qty: ${r['quantity']}, Sender: ${r['sender']}, Receiver: ${r['receiver']}, Van: ${r['vanId']}";
                      } else if (type == 'dispatch') {
                        details =
                            "Ticket: ${r['ticketNum']}, Driver: ${r['driverId']}, Van: ${r['vanId']}, Male: ${r['maleQuantity']}, Female: ${r['femaleQuantity']}";
                      } else if (type == 'rental') {
                        details =
                            "Customer: ${r['customerName']}, Contact: ${r['customerContact']}, Destination: ${r['destination']}";
                      }

                      return DataRow(cells: [
                        DataCell(Text(r['date'] ?? '')),
                        DataCell(Text(r['terminal'] ?? '')),
                        DataCell(Text(type.toString())),
                        DataCell(Text(details)),
                        DataCell(Text(r['status']?.toString() ?? '')),
                      ]);
                    }).toList(),
                  ),
                ),
              );
  }
}
