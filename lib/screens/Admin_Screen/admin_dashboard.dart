import 'package:flutter/material.dart';
import 'package:iconify_flutter/iconify_flutter.dart';
import 'package:iconify_flutter/icons/mdi.dart';

// Import lists
import 'package:vangowebsite/screens/Admin_Screen/terminal_list.dart';
import 'package:vangowebsite/screens/Admin_Screen/manager_account_list.dart';
import 'package:vangowebsite/screens/Admin_Screen/dispatcher_list.dart';
import 'package:vangowebsite/screens/Admin_Screen/driver_list.dart';
import 'package:vangowebsite/screens/Admin_Screen/terminal_request_list.dart';
import 'package:vangowebsite/screens/Admin_Screen/van_list.dart';
import 'package:vangowebsite/screens/Admin_Screen/fare_list.dart';
import 'package:vangowebsite/screens/Admin_Screen/report_list.dart';
import 'package:vangowebsite/screens/Admin_Screen/cooperative_list.dart';
import 'package:vangowebsite/screens/Admin_Screen/commuter_list.dart';
import 'package:vangowebsite/screens/Admin_Screen/terminal_owners_list.dart';

// VanGo theme colors
const Color colorEmerald = Color(0xFF1F7895);
const Color colorBlue = Color(0xFF1D84B5);
const Color colorLightBlue = Color(0xFFE9F1F7);

class AdminDashboard extends StatefulWidget {
  const AdminDashboard({super.key});

  @override
  State<AdminDashboard> createState() => _AdminDashboardState();
}

class _AdminDashboardState extends State<AdminDashboard> {
  String _selectedMenu = "Terminals";
  String _searchQuery = "";
  String? _hoveredItem; // for hover effect

  final List<Map<String, String>> _menuItems = [
    {"label": "Terminals", "icon": Mdi.office_building},
    {"label": "Terminal Owners", "icon": Mdi.account_star}, // NEW ITEM
    {"label": "Managers", "icon": Mdi.account_tie},
    {"label": "Dispatcher", "icon": Mdi.account_clock},
    {"label": "Drivers", "icon": Mdi.steering},
    {"label": "Vans", "icon": Mdi.bus},
    {"label": "Fares", "icon": Mdi.cash_multiple},
    {"label": "Reports", "icon": Mdi.file_chart},
    {"label": "Cooperative", "icon": Mdi.account_group},
    {"label": "Commuters", "icon": Mdi.account},
    {"label": "Terminal Request", "icon": Mdi.file_document},
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Row(
        children: [
          // Sidebar
          Container(
            width: 240,
            color: colorEmerald,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                const SizedBox(height: 20),
                Image.asset("assets/images/VanGo.png", height: 70),
                const SizedBox(height: 6),
                const Text(
                  "VanGo Admin",
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 1.1,
                  ),
                ),
                const Divider(color: Colors.white24, height: 32),

                Expanded(
                  child: ListView(
                    children: _menuItems.map((item) {
                      final isActive = _selectedMenu == item["label"];
                      return MouseRegion(
                        cursor: SystemMouseCursors.click,
                        onEnter: (_) =>
                            setState(() => _hoveredItem = item["label"]!),
                        onExit: (_) => setState(() => _hoveredItem = null),
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 200),
                          margin: const EdgeInsets.symmetric(
                              horizontal: 8, vertical: 4),
                          decoration: BoxDecoration(
                            color: isActive
                                ? colorBlue
                                : _hoveredItem == item["label"]
                                    ? Colors.white.withOpacity(0.1)
                                    : Colors.transparent,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: ListTile(
                            leading: Iconify(
                              item["icon"]!,
                              color: Colors.white,
                              size: 22,
                            ),
                            title: Text(
                              item["label"]!,
                              style: TextStyle(
                                color: Colors.white,
                                fontWeight: isActive
                                    ? FontWeight.bold
                                    : FontWeight.normal,
                              ),
                            ),
                            onTap: () {
                              setState(() {
                                _selectedMenu = item["label"]!;
                              });
                            },
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                ),
              ],
            ),
          ),

          // Main Content
          Expanded(
            child: Column(
              children: [
                // Topbar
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
                            hintText: "Search modules or records...",
                            prefixIcon: const Icon(Icons.search),
                            filled: true,
                            fillColor: Colors.grey.shade100,
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(24),
                              borderSide: BorderSide.none,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 16),

                      // Notification icon
                      Stack(
                        children: [
                          IconButton(
                            onPressed: () {},
                            icon: const Icon(Icons.notifications_outlined),
                          ),
                          Positioned(
                            right: 8,
                            top: 8,
                            child: Container(
                              padding: const EdgeInsets.all(4),
                              decoration: const BoxDecoration(
                                color: Colors.red,
                                shape: BoxShape.circle,
                              ),
                              child: const Text(
                                "3",
                                style: TextStyle(
                                    fontSize: 10, color: Colors.white),
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(width: 16),

                      // Profile
                      Row(
                        children: const [
                          CircleAvatar(
                            radius: 20,
                            backgroundImage:
                                AssetImage("assets/images/vango.png"),
                          ),
                          SizedBox(width: 8),
                          Text("Admin User",
                              style: TextStyle(fontWeight: FontWeight.bold)),
                        ],
                      ),
                    ],
                  ),
                ),

                // Main content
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
    if (_selectedMenu == "Terminals") {
      return TerminalList(searchQuery: _searchQuery);
    } else if (_selectedMenu == "Terminal Owners") {
      return TerminalOwnersList(searchQuery: _searchQuery);
    } else if (_selectedMenu == "Managers") {
      return ManagerAccountList(searchQuery: _searchQuery);
    } else if (_selectedMenu == "Dispatcher") {
      return DispatcherList(searchQuery: _searchQuery);
    } else if (_selectedMenu == "Drivers") {
      return DriverList(searchQuery: _searchQuery);
    } else if (_selectedMenu == "Vans") {
      return VanList(searchQuery: _searchQuery);
    } else if (_selectedMenu == "Fares") {
      return ViewFaresPage(searchQuery: _searchQuery);
    } else if (_selectedMenu == "Reports") {
      return ReportList(searchQuery: _searchQuery);
    } else if (_selectedMenu == "Cooperative") {
      return CooperativeList(searchQuery: _searchQuery);
    } else if (_selectedMenu == "Commuters") {
      return CommuterList(searchQuery: _searchQuery);
    } else if (_selectedMenu == "Terminal Request") {
      return TerminalRequestList(searchQuery: _searchQuery);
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
