import 'package:flutter/material.dart';
import 'package:vangowebsite/service/owner_service/owner_get_dispatchers_service.dart';
import 'package:vangowebsite/service/owner_service/owner_update_dispatcher_status_service.dart';
import 'package:vangowebsite/widgets/owner_widget/owner_add_dispatcher_dialog.dart';

const Color colorBlue = Color(0xFF1D84B5);
const Color colorLightBlue = Color(0xFFE9F1F7);

class DispatcherManagementList extends StatefulWidget {
  final int terminalId;
  const DispatcherManagementList({super.key, required this.terminalId});

  @override
  State<DispatcherManagementList> createState() =>
      _DispatcherManagementListState();
}

class _DispatcherManagementListState extends State<DispatcherManagementList> {
  String _searchQuery = "";
  bool _loading = false;
  List<Dispatcher> _dispatchers = [];
  int? _togglingId; // Track which dispatcher is being updated

  @override
  void initState() {
    super.initState();
    _fetchDispatchers();
  }

  Future<void> _fetchDispatchers() async {
    setState(() => _loading = true);
    try {
      final dispatchers = await OwnerGetDispatchersService.fetchDispatchers();
      setState(() => _dispatchers = dispatchers);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Error fetching dispatchers: $e")),
      );
    } finally {
      setState(() => _loading = false);
    }
  }

  List<Dispatcher> get _filtered {
    if (_searchQuery.isEmpty) return _dispatchers;
    return _dispatchers.where((d) {
      final name = "${d.firstname} ${d.lastname}".toLowerCase();
      final terminal = (d.terminal ?? "").toLowerCase();
      return name.contains(_searchQuery.toLowerCase()) ||
          terminal.contains(_searchQuery.toLowerCase());
    }).toList();
  }

  Future<void> _openAddDispatcherDialog() async {
    final result = await showDialog(
      context: context,
      builder: (_) => OwnerAddDispatcherDialog(terminalId: widget.terminalId),
    );

    if (result != null && result["success"] == true) {
      await _fetchDispatchers();
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Dispatcher added successfully")),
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

  /// ✅ Optimized toggle (with confirmation + instant feedback)
  Future<void> _toggleDispatcherStatus(Dispatcher d) async {
    final newStatus =
        d.status.toLowerCase() == "active" ? "Inactive" : "Active";
    final dispatcherName = "${d.firstname} ${d.lastname}";

    // Show confirmation dialog
    final confirmed =
        await _confirmToggle(dispatcherName, newStatus == "Active");
    if (!confirmed) return;

    // Optimistic UI update
    setState(() {
      _togglingId = d.dispatcherId;
      d.status = newStatus;
    });

    // Send update to backend
    final result = await UpdateDispatcherStatusService.updateStatus(
      dispatcherId: d.dispatcherId,
      status: newStatus,
    );

    if (!mounted) return;
    setState(() => _togglingId = null);

    if (result['success'] == true) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Dispatcher updated to $newStatus")),
      );
    } else {
      // Revert if failed
      setState(() {
        d.status = newStatus == "Active" ? "Inactive" : "Active";
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Error: ${result['message']}")),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final dispatchers = _filtered;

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
                      hintText: "Search dispatchers...",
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
                    padding:
                        const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8)),
                  ),
                  icon: const Icon(Icons.add, color: Colors.white),
                  label: const Text(
                    "Add Dispatcher",
                    style: TextStyle(
                        color: Colors.white, fontWeight: FontWeight.bold),
                  ),
                  onPressed: _openAddDispatcherDialog,
                ),
              ],
            ),
            const SizedBox(height: 20),

            // 📋 Dispatcher List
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
                    : dispatchers.isEmpty
                        ? const Center(
                            child: Text(
                              "No dispatchers found",
                              style: TextStyle(color: Colors.black54),
                            ),
                          )
                        : ListView.separated(
                            itemCount: dispatchers.length,
                            separatorBuilder: (_, __) =>
                                const Divider(height: 1),
                            itemBuilder: (context, index) {
                              final d = dispatchers[index];
                              final isActive =
                                  d.status.toLowerCase() == "active";

                              return ListTile(
                                leading: const CircleAvatar(
                                  backgroundColor: colorBlue,
                                  child: Icon(Icons.person, color: Colors.white),
                                ),
                                title: Text("${d.firstname} ${d.lastname}"),
                                subtitle: Text(
                                  "Terminal: ${d.terminal ?? 'Unknown'}",
                                ),
                                trailing: _togglingId == d.dispatcherId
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
                                            d.status,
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
                                                    d.dispatcherId
                                                ? null
                                                : (_) => Future.microtask(() =>
                                                    _toggleDispatcherStatus(
                                                        d)),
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
