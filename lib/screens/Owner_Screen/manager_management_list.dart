import 'package:flutter/material.dart';
import 'package:vangowebsite/service/owner_service/owner_get_managers_service.dart';
import 'package:vangowebsite/service/owner_service/owner_update_manager_status_service.dart';
import 'package:vangowebsite/widgets/owner_widget/owner_add_manager_dialog.dart';

const Color colorBlue = Color(0xFF1D84B5);
const Color colorLightBlue = Color(0xFFE9F1F7);

class ManagerManagementList extends StatefulWidget {
  final int terminalId;
  const ManagerManagementList({super.key, required this.terminalId});

  @override
  State<ManagerManagementList> createState() => _ManagerManagementListState();
}

class _ManagerManagementListState extends State<ManagerManagementList> {
  String _searchQuery = "";
  bool _loading = false;
  int? _togglingId; // track which manager is being updated
  List<Manager> _managers = [];

  @override
  void initState() {
    super.initState();
    _fetchManagers();
  }

  Future<void> _fetchManagers() async {
    setState(() => _loading = true);
    try {
      final managers = await OwnerGetManagersService.fetchManagers();
      setState(() => _managers = managers);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Error fetching managers: $e")),
      );
    } finally {
      setState(() => _loading = false);
    }
  }

  List<Manager> get _filteredManagers {
    if (_searchQuery.isEmpty) return _managers;
    return _managers.where((m) {
      final name = "${m.firstname} ${m.lastname}".toLowerCase();
      final terminal = (m.terminal ?? "").toLowerCase();
      return name.contains(_searchQuery.toLowerCase()) ||
          terminal.contains(_searchQuery.toLowerCase());
    }).toList();
  }

  Future<void> _openAddManagerDialog() async {
    final result = await showDialog(
      context: context,
      builder: (_) => OwnerAddManagerDialog(terminalId: widget.terminalId),
    );

    if (result != null && result["success"] == true) {
      await _fetchManagers();
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Manager added successfully")),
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
                    color: Colors.white, // ✅ White text for "Yes"
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
        ) ??
        false;
  }

  /// ✅ Toggle manager Active/Inactive (with confirmation)
  Future<void> _toggleManagerStatus(Manager manager) async {
    final isActive = manager.status.toLowerCase() == "active";
    final newStatus = isActive ? "Inactive" : "Active";

    final fullName = "${manager.firstname} ${manager.lastname}";
    final confirmed = await _confirmToggle(fullName, !isActive);
    if (!confirmed) return;

    // Optimistic UI update (instant feedback)
    setState(() {
      _togglingId = manager.managerId;
      manager.status = newStatus;
    });

    final result = await OwnerUpdateManagerStatusService.updateStatus(
      managerId: manager.managerId,
      status: newStatus,
    );

    if (!mounted) return;
    setState(() => _togglingId = null);

    if (result['success'] == true) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Manager updated to $newStatus")),
      );
    } else {
      // Revert if failed
      setState(() {
        manager.status = newStatus == "Active" ? "Inactive" : "Active";
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Error: ${result['message']}")),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final managers = _filteredManagers;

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
                      hintText: "Search managers...",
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
                    "Add Manager",
                    style: TextStyle(
                        color: Colors.white, fontWeight: FontWeight.bold),
                  ),
                  onPressed: _openAddManagerDialog,
                ),
              ],
            ),
            const SizedBox(height: 20),

            // 📋 Manager List
            Expanded(
              child: Container(
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(8),
                  boxShadow: const [
                    BoxShadow(
                      color: Colors.black12,
                      blurRadius: 6,
                      offset: Offset(0, 3),
                    ),
                  ],
                ),
                child: _loading
                    ? const Center(child: CircularProgressIndicator())
                    : managers.isEmpty
                        ? const Center(
                            child: Text(
                              "No managers found",
                              style: TextStyle(color: Colors.black54),
                            ),
                          )
                        : ListView.separated(
                            itemCount: managers.length,
                            separatorBuilder: (_, __) =>
                                const Divider(height: 1),
                            itemBuilder: (context, index) {
                              final m = managers[index];
                              final isActive =
                                  m.status.toLowerCase() == "active";

                              return ListTile(
                                leading: const CircleAvatar(
                                  backgroundColor: colorBlue,
                                  child: Icon(Icons.manage_accounts,
                                      color: Colors.white),
                                ),
                                title: Text(
                                  "${m.firstname} ${m.lastname}",

                                ),
                                subtitle:
                                    Text("Terminal: ${m.terminal ?? 'Unknown'}"),
                                trailing: _togglingId == m.managerId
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
                                            m.status,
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
                                                    m.managerId
                                                ? null
                                                : (_) => Future.microtask(() =>
                                                    _toggleManagerStatus(m)),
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
