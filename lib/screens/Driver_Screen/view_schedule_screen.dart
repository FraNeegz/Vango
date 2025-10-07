import 'package:flutter/material.dart';


// Color palette
const Color colorEmerald = Color(0xFF1F7895);
const Color colorBlue = Color(0xFF1D84B5);
const Color colorLightBlue = Color(0xFFE9F1F7);

class ViewScheduleScreen extends StatefulWidget {
  final String terminalName;

  const ViewScheduleScreen({super.key, required this.terminalName});

  @override
  State<ViewScheduleScreen> createState() => _ViewScheduleScreenState();
}

class _ViewScheduleScreenState extends State<ViewScheduleScreen> {
  List<Map<String, dynamic>> _scheduleList = [];
  bool _isLoading = true;
  String? _errorMessage;
/*
  @override
  void initState() {
    super.initState();
    _fetchScheduleData();
  }

  Future<void> _fetchScheduleData() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final schedules =
          await ScheduleService.getSchedulesByTerminal(widget.terminalName);
      setState(() {
        _scheduleList = schedules;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _scheduleList = [];
        _isLoading = false;
        _errorMessage = e.toString();
      });
    }
  }
*/
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: colorLightBlue,
      appBar: AppBar(
        backgroundColor: colorEmerald,
        title: Text("Schedules - ${widget.terminalName}"),
      ),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Container(
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
            boxShadow: const [
              BoxShadow(
                color: Colors.black12,
                blurRadius: 8,
                offset: Offset(0, 4),
              ),
            ],
          ),
          child: _isLoading
              ? const Center(child: CircularProgressIndicator())
              : _errorMessage != null
                  ? Center(
                      child: Text(
                        _errorMessage!,
                        style: const TextStyle(color: Colors.red, fontSize: 16),
                        textAlign: TextAlign.center,
                      ),
                    )
                  : _scheduleList.isEmpty
                      ? const Center(
                          child: Text(
                            "No schedules found for today.",
                            style: TextStyle(color: colorBlue, fontSize: 18),
                          ),
                        )
                      : SingleChildScrollView(
                          scrollDirection: Axis.horizontal,
                          child: DataTable(
                            headingRowColor:
                                WidgetStateProperty.all(colorBlue.withOpacity(0.1)),
                            columns: const [
                              DataColumn(label: Text("Destination")),
                              DataColumn(label: Text("Terminal")),
                              DataColumn(label: Text("Driver")),
                              DataColumn(label: Text("Plate Number")),
                              DataColumn(label: Text("Cooperative")),
                              DataColumn(label: Text("Date")),
                              DataColumn(label: Text("Arrival Time")),
                            ],
                            rows: _scheduleList.map((schedule) {
                              return DataRow(
                                cells: [
                                  DataCell(Text(schedule['destination'] ?? '')),
                                  DataCell(Text(schedule['terminalName'] ?? '')),
                                  DataCell(Text(schedule['driverName'] ?? '')),
                                  DataCell(Text(schedule['plateNum'] ?? '')),
                                  DataCell(Text(schedule['cooperativeName'] ?? '')),
                                  DataCell(Text(schedule['date'] ?? '')),
                                  DataCell(Text(schedule['arrival'] ?? '')),
                                ],
                              );
                            }).toList(),
                          ),
                        ),
        ),
      ),
    );
  }
}
