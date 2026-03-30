import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';
import 'dashboard_page.dart';
import 'products_page.dart';
import 'inventory_page.dart';
import 'maintenance_page.dart';
import 'add_maintenance_report_page.dart';
import 'more_page.dart';

class HomeShell extends StatefulWidget {
  const HomeShell({super.key});

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  int _selectedIndex = 0;

  @override
  Widget build(BuildContext context) {
    final authProvider = Provider.of<AuthProvider>(context);
    final isAdmin = authProvider.isAdmin;

    final List<Widget> pages = [
      const DashboardPage(),
      const ProductsPage(),
      const InventoryPage(),
      isAdmin ? const MaintenancePage() : const AddMaintenanceReportPage(),
      const MorePage(),
    ];

    final List<BottomNavigationBarItem> navItems = [
      const BottomNavigationBarItem(
        icon: Icon(Icons.dashboard_outlined),
        activeIcon: Icon(Icons.dashboard),
        label: 'Dashboard',
      ),
      const BottomNavigationBarItem(
        icon: Icon(Icons.shopping_bag_outlined),
        activeIcon: Icon(Icons.shopping_bag),
        label: 'Products',
      ),
      const BottomNavigationBarItem(
        icon: Icon(Icons.inventory_2_outlined),
        activeIcon: Icon(Icons.inventory_2),
        label: 'Inventory',
      ),
      BottomNavigationBarItem(
        icon: Icon(isAdmin ? Icons.build_outlined : Icons.report_problem_outlined),
        activeIcon: Icon(isAdmin ? Icons.build : Icons.report_problem),
        label: isAdmin ? 'Maintenance' : 'Report',
      ),
      const BottomNavigationBarItem(
        icon: Icon(Icons.menu),
        activeIcon: Icon(Icons.menu),
        label: 'More',
      ),
    ];

    return Scaffold(
      body: pages[_selectedIndex < pages.length ? _selectedIndex : 0],
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.1),
              blurRadius: 10,
              offset: const Offset(0, -2),
            ),
          ],
        ),
        child: BottomNavigationBar(
          type: BottomNavigationBarType.fixed, // Necessary for more than 3 items
          currentIndex: _selectedIndex < pages.length ? _selectedIndex : 0,
          onTap: (index) {
            setState(() {
              _selectedIndex = index;
            });
          },
          items: navItems,
        ),
      ),
    );
  }
}
