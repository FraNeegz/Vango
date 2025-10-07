import 'package:flutter/material.dart';
import 'package:vangowebsite/service/owner_service/owner_get_vans_service.dart';
import 'package:vangowebsite/service/owner_service/owner_update_van_status_service.dart';
import 'package:vangowebsite/widgets/owner_widget/owner_add_van_dialog.dart';

const Color colorBlue = Color(0xFF1D84B5);
const Color colorLightBlue = Color(0xFFE9F1F7);

class VanManagementList extends StatefulWidget {
  final int terminalId;
  const VanManagementList({super.key, required this.terminalId});

  @override
  State<VanManagementList> createState() => _VanManagementListState();
}

class _VanManagementListState extends State<VanManagementList> {
  String _searchQuery = "";
  bool _loading = true;
  int? _togglingId; // ✅ Track which van is being updated
  List<Van> _vans = [];

  @override
  void initState() {
    super.initState();
    _loadVans();
  }

  Future<void> _loadVans() async {
    setState(() => _loading = true);
    try {
      final list = await OwnerGetVansService.fetchVans(
        terminalId: widget.terminalId,
      );
      setState(() => _vans = list);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Error loading vans: $e")),
      );
    } finally {
      setState(() => _loading = false);
    }
  }

  List<Van> get _filteredVans {
    if (_searchQuery.isEmpty) return _vans;
    return _vans.where((v) {
      return v.plateNum.toLowerCase().contains(_searchQuery.toLowerCase()) ||
          v.cooperative.toLowerCase().contains(_searchQuery.toLowerCase());
    }).toList();
  }

  Future<void> _openAddVanDialog() async {
    final result = await showDialog(
      context: context,
      builder: (_) => OwnerAddVanDialog(terminalId: widget.terminalId),
    );

    if (!mounted) return;
    if (result != null && result["success"] == true) {
      await _loadVans();
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Van added successfully")),
      );
    } else if (result != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Error: ${result["message"]}")),
      );
    }
  }

  /// ✅ Confirmation dialog (white “Yes” button)
  Future<bool> _confirmToggle(String plateNum, bool newValue) async {
    return await showDialog<bool>(
          context: context,
          builder: (context) => AlertDialog(
            title: const Text("Confirm Action"),
            content: Text(
              "Are you sure you want to ${newValue ? 'activate' : 'deactivate'} van $plateNum?",
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context, false),
                child: const Text(
                  "Cancel",
                ),
              ),
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: colorBlue,
                ),
                onPressed: () => Navigator.pop(context, true),
                child: const Text(
                  "Yes",
                  style: TextStyle(
                    color: Colors.white, // ✅ White text for Yes
                  ),
                ),
              ),
            ],
          ),
        ) ??
        false;
  }

  /// ✅ Toggle van Active/Inactive (with confirmation)
  Future<void> _toggleVanStatus(Van van) async {
    final isActive = van.status.toLowerCase() == "active";
    final newStatus = isActive ? "Inactive" : "Active";

    // Ask for confirmation
    final confirmed = await _confirmToggle(van.plateNum, !isActive);
    if (!confirmed) return;

    // Optimistic UI update (instant feedback)
    setState(() {
      _togglingId = van.vanId;
      van.status = newStatus;
    });

    // Send request to backend
    final result = await OwnerUpdateVanStatusService.updateStatus(
      vanId: van.vanId,
      status: newStatus,
    );

    if (!mounted) return;
    setState(() => _togglingId = null);

    if (result['success'] == true) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Van updated to $newStatus")),
      );
    } else {
      // Revert if failed
      setState(() {
        van.status = newStatus == "Active" ? "Inactive" : "Active";
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Error: ${result['message']}")),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final vans = _filteredVans;

    return Scaffold(
      backgroundColor: colorLightBlue,
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            // 🔍 Search + ➕ Add button
            Row(
              children: [
                Expanded(
                  child: TextField(
                    decoration: InputDecoration(
                      hintText: "Search vans...",
                      prefixIcon: const Icon(Icons.search),
                      filled: true,
                      fillColor: Colors.white,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                        borderSide: BorderSide.none,
                      ),
                    ),
                    onChanged: (value) {
                      setState(() => _searchQuery = value);
                    },
                  ),
                ),
                const SizedBox(width: 12),
                ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: colorBlue,
                    padding: const EdgeInsets.symmetric(
                        horizontal: 16, vertical: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                  icon: const Icon(Icons.add, color: Colors.white),
                  label: const Text(
                    "Add Van",
                    style: TextStyle(
                        color: Colors.white, fontWeight: FontWeight.bold),
                  ),
                  onPressed: _openAddVanDialog,
                ),
              ],
            ),
            const SizedBox(height: 20),

            // 📋 Van List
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
                    : vans.isEmpty
                        ? const Center(
                            child: Text(
                              "No vans found",
                              style: TextStyle(color: Colors.black54),
                            ),
                          )
                        : ListView.separated(
                            itemCount: vans.length,
                            separatorBuilder: (_, __) =>
                                const Divider(height: 1),
                            itemBuilder: (context, index) {
                              final v = vans[index];
                              final isActive =
                                  v.status.toLowerCase() == "active";

                              return ListTile(
                                leading: const Icon(Icons.directions_bus,
                                    color: colorBlue),
                                title: Text(
                                  v.plateNum,

                                ),
                                subtitle: Text(
                                  "${v.cooperative} • Capacity: ${v.quantity}",
                                ),
                                trailing: _togglingId == v.vanId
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
                                            v.status,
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
                                            onChanged: _togglingId == v.vanId
                                                ? null
                                                : (_) => Future.microtask(() =>
                                                    _toggleVanStatus(v)),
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
