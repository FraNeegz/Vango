import 'package:flutter/material.dart';


const Color colorEmerald = Color(0xFF1F7895);
const Color colorBlue = Color(0xFF1D84B5);
const Color colorLightBlue = Color(0xFFE9F1F7);

class RentalRequestScreen extends StatefulWidget {
  const RentalRequestScreen({super.key});

  @override
  State<RentalRequestScreen> createState() => _RentalRequestScreenState();
}

class _RentalRequestScreenState extends State<RentalRequestScreen> {
  List<Map<String, dynamic>> _rentalRequests = [];
  bool _isLoading = false;
/*
  @override
  void initState() {
    super.initState();
    _fetchPendingRentalRequests();
  }

  Future<void> _fetchPendingRentalRequests() async {
    setState(() => _isLoading = true);

    try {
      final results = await ManageRentalService.getPendingRentals();
      setState(() => _rentalRequests = results);
    } catch (e) {
      debugPrint("Error fetching rentals: $e");
    } finally {
      setState(() => _isLoading = false);
    }
  }

  Future<void> _acceptRental(Map<String, dynamic> rental) async {
    final response = await ManageRentalService.acceptRental(rental['rentalId']);

    if (response['success'] == true) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(response['message'] ?? "Rental accepted"),
          backgroundColor: Colors.green,
        ),
      );
      _fetchPendingRentalRequests();
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(response['message'] ?? "Failed to accept rental"),
          backgroundColor: Colors.red,
        ),
      );
    }
  }
*/
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: colorLightBlue,
      appBar: AppBar(
        title: const Text("Pending Rental Requests"),
        backgroundColor: colorEmerald,
      ),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Container(
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
            boxShadow: const [
              BoxShadow(color: Colors.black12, blurRadius: 8, offset: Offset(0, 4)),
            ],
          ),
          child: _isLoading
              ? const Center(child: CircularProgressIndicator())
              : _rentalRequests.isEmpty
                  ? const Center(
                      child: Text(
                        "No pending rental requests",
                        style: TextStyle(color: colorBlue, fontSize: 18),
                      ),
                    )
                  : SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: DataTable(
                        headingRowColor: WidgetStateProperty.all(colorBlue.withOpacity(0.1)),
                        columns: const [
                          DataColumn(label: Text("Destination")),
                          DataColumn(label: Text("Date")),
                          DataColumn(label: Text("Contact")),
                          DataColumn(label: Text("Quantity")),
                          DataColumn(label: Text("Date Needed")),
                          DataColumn(label: Text("Days")),
                          DataColumn(label: Text("Action")),
                        ],
                        rows: _rentalRequests.map((r) {
                          return DataRow(
                            cells: [
                              DataCell(Text(r['destination'] ?? '')),
                              DataCell(Text(r['date'] ?? '')),
                              DataCell(Text(r['customerContact'] ?? '')),
                              DataCell(Text(r['quantity']?.toString() ?? '')),
                              DataCell(Text(r['dateNeed'] ?? '')),
                              DataCell(Text(r['days']?.toString() ?? '')),
                              DataCell(
                                ElevatedButton(
                                  onPressed: () => Placeholder(),
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: colorBlue,
                                    foregroundColor: Colors.white,
                                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                                  ),
                                  child: const Text("Accept"),
                                ),
                              ),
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
