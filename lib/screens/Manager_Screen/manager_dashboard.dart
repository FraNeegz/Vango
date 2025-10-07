import 'package:flutter/material.dart';
import 'package:iconify_flutter/iconify_flutter.dart';
import 'package:iconify_flutter/icons/mdi.dart';
import 'package:vangowebsite/screens/Manager_Screen/dispatcher_management_list.dart';
import 'package:vangowebsite/screens/Manager_Screen/van_management_list.dart';
import 'package:vangowebsite/screens/Manager_Screen/cargo_records_list.dart';
import 'package:vangowebsite/screens/Admin_Screen/driver_list.dart';

class ManagerDashboard extends StatefulWidget {
  final int terminalId;
  final String terminalName;
  final String managerUsername;

  const ManagerDashboard({
    super.key,
    required this.terminalId,
    required this.terminalName,
    required this.managerUsername,
  });

  @override
  State<ManagerDashboard> createState() => _ManagerDashboardState();
}

class _ManagerDashboardState extends State<ManagerDashboard> {
  String _selectedMenu = "Drivers";
  String _searchQuery = "";

  final List<Map<String, String>> _menuItems = [
    {"label": "Drivers", "icon": Mdi.steering},
    {"label": "Dispatchers", "icon": Mdi.account_clock},
    {"label": "Vans", "icon": Mdi.bus},
    {"label": "Cargo Records", "icon": Mdi.package_variant_closed},
    {"label": "Dispatch Records", "icon": Mdi.clipboard_text},
    {"label": "Cooperative", "icon": Mdi.account_group},
    {"label": "Membership Request", "icon": Mdi.file_document},
    {"label": "Manage Fare", "icon": Mdi.cash_multiple},
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Row(
        children: [
          // Sidebar
          Container(
            width: 240,
            color: Colors.blue.shade700,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                const SizedBox(height: 20),
                Image.asset("assets/images/VanGo.png", height: 80),
                const SizedBox(height: 8),
                const Text(
                  "VanGo",
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 1.2,
                  ),
                ),
                const Divider(color: Colors.white54, height: 32, thickness: 0.5),

                Expanded(
                  child: ListView(
                    children: _menuItems.map((item) {
                      return ListTile(
                        leading: Iconify(
                          item["icon"]!,
                          color: _selectedMenu == item["label"]
                              ? Colors.white
                              : Colors.white70,
                          size: 22,
                        ),
                        title: Text(
                          item["label"]!,
                          style: TextStyle(
                            color: _selectedMenu == item["label"]
                                ? Colors.white
                                : Colors.white70,
                            fontWeight: _selectedMenu == item["label"]
                                ? FontWeight.bold
                                : FontWeight.normal,
                          ),
                        ),
                        selected: _selectedMenu == item["label"],
                        onTap: () {
                          setState(() {
                            _selectedMenu = item["label"]!;
                          });
                        },
                      );
                    }).toList(),
                  ),
                ),
              ],
            ),
          ),

          // Main content
          Expanded(
            child: Column(
              children: [
                // AppBar replacement
                Container(
                  height: 70,
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.05),
                        blurRadius: 4,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  child: Row(
                    children: [
                      // Search bar
                      Expanded(
                        child: TextField(
                          onChanged: (val) {
                            setState(() {
                              _searchQuery = val;
                            });
                          },
                          decoration: InputDecoration(
                            hintText: "Search...",
                            prefixIcon: const Icon(Icons.search),
                            filled: true,
                            fillColor: Colors.grey.shade100,
                            contentPadding: const EdgeInsets.symmetric(
                              vertical: 0,
                              horizontal: 16,
                            ),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(8),
                              borderSide: BorderSide.none,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 16),

                      // Notification bell
                      IconButton(
                        onPressed: () {},
                        icon: const Icon(Icons.notifications_outlined),
                      ),
                      const SizedBox(width: 16),

                      // User profile
                      Row(
                        children: [
                          const CircleAvatar(
                            radius: 20,
                            backgroundImage:
                                AssetImage("assets/images/vango.png"),
                          ),
                          const SizedBox(width: 8),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(
                                widget.managerUsername,
                                style: const TextStyle(
                                    fontWeight: FontWeight.bold, fontSize: 14),
                              ),
                              const Text(
                                "Manager",
                                style: TextStyle(
                                  fontSize: 12,
                                  color: Colors.black54,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ],
                  ),
                ),

                // Main screen content
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: _buildContent(),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildContent() {
    if (_selectedMenu == "Drivers") {
      return DriverList(searchQuery: _searchQuery);
    } else if (_selectedMenu == "Dispatchers") {
      return DispatcherManagementList(
        terminalId: widget.terminalId,
        terminalName: widget.terminalName,
        searchQuery: _searchQuery,
      );
    } else if (_selectedMenu == "Vans") {
      return VanManagementList(
        terminalId: widget.terminalId,
        terminalName: widget.terminalName,
        searchQuery: _searchQuery,
      );
    } else if (_selectedMenu == "Cargo Records") {
      return CargoRecordsList(
        terminalId: widget.terminalId,
        terminalName: widget.terminalName,
        searchQuery: _searchQuery,
      );
    } else {
      return Center(
        child: Text(
          "📄 $_selectedMenu Page (coming soon)",
          style: const TextStyle(fontSize: 18, color: Colors.black54),
        ),
      );
    }
  }
}
