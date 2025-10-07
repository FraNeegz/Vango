import 'package:flutter/material.dart';
import 'package:vangowebsite/service/owner_service/owner_get_driver_service.dart';
import 'package:vangowebsite/service/owner_service/owner_update_driver_status_service.dart';
import 'package:vangowebsite/widgets/owner_widget/owner_add_driver_dialog.dart';

const Color colorBlue = Color(0xFF1D84B5);
const Color colorLightBlue = Color(0xFFE9F1F7);

class DriverManagementList extends StatefulWidget {
  final int terminalId;
  const DriverManagementList({super.key, required this.terminalId});

  @override
  State<DriverManagementList> createState() => _DriverManagementListState();
}

class _DriverManagementListState extends State<DriverManagementList> {
  String _searchQuery = "";
  bool _loading = true;
  int? _togglingId; // track which driver is being updated
  List<Map<String, dynamic>> _drivers = [];

  @override
  void initState() {
    super.initState();
    _loadDrivers();
  }

  Future<void> _loadDrivers() async {
    setState(() => _loading = true);
    try {
      final list = await OwnerGetDriversService.fetchDrivers(widget.terminalId);
      setState(() => _drivers = list);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Error loading drivers: $e")),
      );
    } finally {
      setState(() => _loading = false);
    }
  }

  List<Map<String, dynamic>> get _filtered {
    if (_searchQuery.isEmpty) return _drivers;
    return _drivers.where((d) {
      final name =
          "${d["firstname"] ?? ""} ${d["lastname"] ?? ""}".toLowerCase();
      final van = (d["plateNum"] ?? "").toLowerCase();
      return name.contains(_searchQuery.toLowerCase()) ||
          van.contains(_searchQuery.toLowerCase());
    }).toList();
  }

  Future<void> _openAddDriverDialog() async {
    final result = await showDialog(
      context: context,
      builder: (_) => OwnerAddDriverDialog(
        terminalId: widget.terminalId,
        cooperativeId: 1, // TODO: replace with real cooperative
        vanId: 1, // TODO: replace with real van
      ),
    );

    if (result != null && result["success"] == true) {
      await _loadDrivers();
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Driver added successfully")),
      );
    } else if (result != null) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Error: ${result["message"]}")),
      );
    }
  }

  /// ✅ Confirmation dialog before toggling
  Future<bool> _confirmToggle(String name, bool newValue) async {
    return await showDialog<bool>(
          context: context,
          builder: (context) => AlertDialog(
            title: const Text("Confirm Action"),
            content: Text(
              "Are you sure you want to ${newValue ? 'activate' : 'deactivate'} $name?",
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context, false),
                child: const Text("Cancel"),
              ),
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: colorBlue,
                ),
                onPressed: () => Navigator.pop(context, true),
                child: const Text(
                  "Yes",
                  style: TextStyle(
                    color: Colors.white, // ✅ makes the text white
                  ),
                ),
              ),
            ],
          ),
        ) ??
        false;
  }

  /// ✅ Optimized toggle (with confirmation + instant feedback)
  Future<void> _toggleDriverStatus(Map<String, dynamic> driver) async {
    final driverId = int.parse(driver["driverId"].toString());
    final currentStatus = (driver["status"] ?? "").toString();
    final isCurrentlyActive = currentStatus.toLowerCase() == "active";
    final newStatus = isCurrentlyActive ? "Inactive" : "Active";

    final driverName =
        "${driver["firstname"] ?? ""} ${driver["lastname"] ?? ""}".trim();

    // Ask for confirmation
    final confirmed =
        await _confirmToggle(driverName, !isCurrentlyActive);
    if (!confirmed) return;

    // Optimistic UI update
    setState(() {
      _togglingId = driverId;
      driver["status"] = newStatus;
    });

    final result = await OwnerUpdateDriverStatusService.updateDriverStatus(
      driverId: driverId,
      status: newStatus,
    );

    if (!mounted) return;
    setState(() => _togglingId = null);

    if (result["success"] == true) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Driver updated to $newStatus")),
      );
    } else {
      // Revert if failed
      setState(() {
        driver["status"] = newStatus == "Active" ? "Inactive" : "Active";
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Error: ${result["message"]}")),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final filtered = _filtered;

    return Scaffold(
      backgroundColor: colorLightBlue,
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            // 🔍 Search bar + ➕ Add button
            Row(
              children: [
                Expanded(
                  child: TextField(
                    decoration: InputDecoration(
                      hintText: "Search drivers...",
                      prefixIcon: const Icon(Icons.search),
                      filled: true,
                      fillColor: Colors.white,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                        borderSide: BorderSide.none,
                      ),
                    ),
                    onChanged: (value) =>
                        setState(() => _searchQuery = value),
                  ),
                ),
                const SizedBox(width: 12),
                ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: colorBlue,
                    padding: const EdgeInsets.symmetric(
                        horizontal: 16, vertical: 14),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8)),
                  ),
                  icon: const Icon(Icons.add, color: Colors.white),
                  label: const Text(
                    "Add Driver",
                    style: TextStyle(
                        color: Colors.white, fontWeight: FontWeight.bold),
                  ),
                  onPressed: _openAddDriverDialog,
                ),
              ],
            ),
            const SizedBox(height: 20),

            // 🧍 Driver List
            Expanded(
              child: Container(
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(8),
                  boxShadow: const [
                    BoxShadow(
                        color: Colors.black12,
                        blurRadius: 6,
                        offset: Offset(0, 3))
                  ],
                ),
                child: _loading
                    ? const Center(child: CircularProgressIndicator())
                    : filtered.isEmpty
                        ? const Center(
                            child: Text(
                              "No drivers found",
                              style: TextStyle(color: Colors.black54),
                            ),
                          )
                        : ListView.separated(
                            itemCount: filtered.length,
                            separatorBuilder: (_, __) =>
                                const Divider(height: 1),
                            itemBuilder: (context, index) {
                              final d = filtered[index];
                              final isActive = (d["status"] ?? "")
                                      .toString()
                                      .toLowerCase() ==
                                  "active";

                              return ListTile(
                                leading: const CircleAvatar(
                                  backgroundColor: colorBlue,
                                  child: Icon(Icons.person,
                                      color: Colors.white),
                                ),
                                title: Text(
                                  "${d["firstname"] ?? ""} ${d["lastname"] ?? ""}",

                                ),
                                subtitle: Text(
                                  "Van: ${d["plateNum"] ?? "N/A"}",
                                ),
                                trailing: _togglingId ==
                                        int.parse(d["driverId"].toString())
                                    ? const SizedBox(
                                        width: 24,
                                        height: 24,
                                        child: CircularProgressIndicator(
                                          strokeWidth: 2,
                                          color: colorBlue,
                                        ),
                                      )
                                    : Row(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          Text(
                                            isActive
                                                ? "Active"
                                                : "Inactive",
                                            style: TextStyle(
                                              fontWeight: FontWeight.bold,
                                              color: isActive
                                                  ? Colors.green
                                                  : Colors.red,
                                            ),
                                          ),
                                          const SizedBox(width: 10),
                                          Switch(
                                            value: isActive,
                                            activeColor: Colors.green,
                                            inactiveThumbColor: Colors.red,
                                            onChanged: _togglingId ==
                                                    int.parse(
                                                        d["driverId"].toString())
                                                ? null
                                                : (_) => Future.microtask(() =>
                                                    _toggleDriverStatus(d)),
                                          ),
                                        ],
                                      ),
                              );
                            },
                          ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
