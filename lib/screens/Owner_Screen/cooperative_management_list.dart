import 'package:flutter/material.dart';
import 'package:vangowebsite/service/owner_service/owner_get_cooperative_service.dart';
import 'package:vangowebsite/service/owner_service/owner_update_cooperative_status_service.dart';
import 'package:vangowebsite/widgets/owner_widget/owner_add_cooperative_dialog.dart';

const Color colorBlue = Color(0xFF1D84B5);
const Color colorLightBlue = Color(0xFFE9F1F7);

class CooperativeManagementList extends StatefulWidget {
  final int terminalId;
  const CooperativeManagementList({super.key, required this.terminalId});

  @override
  State<CooperativeManagementList> createState() =>
      _CooperativeManagementListState();
}

class _CooperativeManagementListState extends State<CooperativeManagementList> {
  String _searchQuery = "";
  bool _loading = false;
  int? _togglingId; // Track which cooperative is being updated
  List<Cooperative> _cooperatives = [];

  @override
  void initState() {
    super.initState();
    _fetchCooperatives();
  }

  Future<void> _fetchCooperatives() async {
    setState(() => _loading = true);
    try {
      final cooperatives =
          await OwnerGetCooperativesService.fetchCooperatives();
      setState(() => _cooperatives = cooperatives);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Error fetching cooperatives: $e")),
      );
    } finally {
      setState(() => _loading = false);
    }
  }

  List<Cooperative> get _filtered {
    if (_searchQuery.isEmpty) return _cooperatives;
    return _cooperatives.where((c) {
      final name = (c.name ?? "").toLowerCase();
      final address = (c.address ?? "").toLowerCase();
      return name.contains(_searchQuery.toLowerCase()) ||
          address.contains(_searchQuery.toLowerCase());
    }).toList();
  }

  Future<void> _openAddCooperativeDialog() async {
    final result = await showDialog(
      context: context,
      builder: (_) => OwnerAddCooperativeDialog(terminalId: widget.terminalId),
    );

    if (result != null && result["success"] == true) {
      await _fetchCooperatives();
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Cooperative added successfully")),
      );
    } else if (result != null) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Error: ${result["message"]}")),
      );
    }
  }

  /// ✅ Confirmation dialog (white “Yes” button)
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
                child: const Text(
                  "Cancel",
                  style: TextStyle(color: Colors.grey),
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
                    color: Colors.white, // ✅ White text
                  ),
                ),
              ),
            ],
          ),
        ) ??
        false;
  }

  /// ✅ Toggle cooperative Active/Inactive (with confirmation)
  Future<void> _toggleCooperativeStatus(Cooperative coop) async {
    final isActive = coop.status.toLowerCase() == "active";
    final newStatus = isActive ? "Inactive" : "Active";

    final confirmed = await _confirmToggle(coop.name ?? "this cooperative", !isActive);
    if (!confirmed) return;

    // Optimistic update (instant feedback)
    setState(() {
      _togglingId = coop.cooperativeId;
      coop.status = newStatus;
    });

    final result = await OwnerUpdateCooperativeStatusService.updateStatus(
      cooperativeId: coop.cooperativeId,
      status: newStatus,
    );

    if (!mounted) return;
    setState(() => _togglingId = null);

    if (result['success'] == true) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Cooperative updated to $newStatus")),
      );
    } else {
      // Revert UI if failed
      setState(() {
        coop.status = newStatus == "Active" ? "Inactive" : "Active";
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Error: ${result['message']}")),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final cooperatives = _filtered;

    return Scaffold(
      backgroundColor: colorLightBlue,
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            // 🔎 Search + ➕ Add button
            Row(
              children: [
                Expanded(
                  child: TextField(
                    decoration: InputDecoration(
                      hintText: "Search cooperatives...",
                      prefixIcon: const Icon(Icons.search),
                      filled: true,
                      fillColor: Colors.white,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                        borderSide: BorderSide.none,
                      ),
                    ),
                    onChanged: (val) => setState(() => _searchQuery = val),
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
                    "Add Cooperative",
                    style: TextStyle(
                        color: Colors.white, fontWeight: FontWeight.bold),
                  ),
                  onPressed: _openAddCooperativeDialog,
                ),
              ],
            ),
            const SizedBox(height: 20),

            // 📋 Cooperative List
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
                    : cooperatives.isEmpty
                        ? const Center(
                            child: Text(
                              "No cooperatives found",
                              style: TextStyle(color: Colors.black54),
                            ),
                          )
                        : ListView.separated(
                            itemCount: cooperatives.length,
                            separatorBuilder: (_, __) =>
                                const Divider(height: 1),
                            itemBuilder: (context, index) {
                              final c = cooperatives[index];
                              final isActive =
                                  c.status.toLowerCase() == "active";

                              return ListTile(
                                leading: const CircleAvatar(
                                  backgroundColor: colorBlue,
                                  child: Icon(Icons.business,
                                      color: Colors.white),
                                ),
                                title: Text(
                                  c.name ?? "",

                                ),
                                subtitle: Text(c.address ?? ""),
                                trailing: _togglingId == c.cooperativeId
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
                                            c.status,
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
                                                    c.cooperativeId
                                                ? null
                                                : (_) => Future.microtask(() =>
                                                    _toggleCooperativeStatus(c)),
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

// ✅ Model class for Cooperative
class Cooperative {
  final int cooperativeId;
  final String? name;
  final String? address;
  String status; // mutable for live UI updates

  Cooperative({
    required this.cooperativeId,
    this.name,
    this.address,
    required this.status,
  });

  factory Cooperative.fromJson(Map<String, dynamic> json) {
    return Cooperative(
      cooperativeId: json['cooperativeId'] != null
          ? int.tryParse(json['cooperativeId'].toString()) ?? 0
          : 0,
      name: json['name'],
      address: json['address'],
      status: json['status'] ?? "Inactive",
    );
  }
}
