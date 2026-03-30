import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../core/app_theme.dart';
import '../core/constants.dart';
import '../widgets/stat_card.dart';
import '../providers/auth_provider.dart';
import '../data/database_helper.dart';
import 'products_page.dart';
import 'inventory_page.dart';
import 'maintenance_page.dart';
import 'maintenance_reports_page.dart';
import 'add_maintenance_report_page.dart';

class DashboardPage extends StatefulWidget {
  const DashboardPage({super.key});

  @override
  State<DashboardPage> createState() => _DashboardPageState();
}

class _DashboardPageState extends State<DashboardPage> {
  final DatabaseHelper _dbHelper = DatabaseHelper();

  bool _isLoading = true;
  int _totalProducts = 0;
  int _totalInventory = 0;
  int _pendingMaintenance = 0;

  List<Map<String, dynamic>> _recentProducts = [];
  Map<String, dynamic>? _latestReport;
  Map<String, dynamic>? _mostActiveUser;
  Map<String, dynamic>? _latestProduct;

  final String _lastUpdate = DateFormat(
    'yyyy-MM-dd HH:mm:ss',
  ).format(DateTime.now());

  @override
  void initState() {
    super.initState();
    _loadDashboardData();
  }

  Future<void> _loadDashboardData() async {
    setState(() => _isLoading = true);

    _totalProducts = await _dbHelper.getProductCount();
    _totalInventory = await _dbHelper.getInventoryItemCount();
    final pendingReports = await _dbHelper.getPendingReportCount();
    final pendingTasks = await _dbHelper.getPendingTaskCount();
    _pendingMaintenance = pendingReports + pendingTasks;

    _recentProducts = await _dbHelper.getRecentProducts(limit: 5);
    _latestReport = await _dbHelper.getLatestReport();
    _mostActiveUser = await _dbHelper.getMostActiveUser();
    _latestProduct = await _dbHelper.getLatestProduct();

    setState(() => _isLoading = false);
  }

  @override
  Widget build(BuildContext context) {
    final authProvider = Provider.of<AuthProvider>(context);
    final user = authProvider.currentUser;
    final username = user?.username ?? 'Guest';
    final isAdmin = authProvider.isAdmin;
    final isStudent = authProvider.isStudent;

    return Scaffold(
      backgroundColor: AppTheme.surface,
      appBar: AppBar(
        title: const Text('Dashboard'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _loadDashboardData,
          ),
          if (isAdmin && _pendingMaintenance > 0)
            Stack(
              children: [
                IconButton(
                  icon: const Icon(Icons.notifications),
                  onPressed: () {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(
                          'You have $_pendingMaintenance pending reports',
                        ),
                      ),
                    );
                  },
                ),
                Positioned(
                  right: 8,
                  top: 8,
                  child: Container(
                    padding: const EdgeInsets.all(4),
                    decoration: const BoxDecoration(
                      color: AppTheme.danger,
                      shape: BoxShape.circle,
                    ),
                    child: Text(
                      _pendingMaintenance.toString(),
                      style: const TextStyle(
                        fontSize: 10,
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
              ],
            ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: _loadDashboardData,
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Welcome, $username${isStudent ? " (Student)" : ""} 👋',
                      style: Theme.of(context).textTheme.headlineMedium,
                    ),
                    const SizedBox(height: 24),

                    // ── Student Dashboard ──
                    if (isStudent) ...[
                      // Report an Issue card
                      StatCard(
                        title: 'Report an Issue',
                        value: 'Add New',
                        icon: Icons.warning_amber_rounded,
                        color: AppTheme.warning,
                        onTap: () async {
                          final result = await Navigator.of(context).push(
                            MaterialPageRoute(
                              builder: (context) =>
                                  const AddMaintenanceReportPage(),
                            ),
                          );
                          if (result == true) _loadDashboardData();
                        },
                      ),

                      const SizedBox(height: 24),

                      // General Overview
                      Text(
                        'General Overview',
                        style: Theme.of(context).textTheme.titleLarge,
                      ),
                      const SizedBox(height: 12),
                      Card(
                        elevation: 0,
                        margin: EdgeInsets.zero,
                        shape: RoundedRectangleBorder(
                          borderRadius:
                              BorderRadius.circular(AppTheme.radiusMd),
                          side: BorderSide(
                            color: AppTheme.divider.withOpacity(0.5),
                          ),
                        ),
                        child: ListView(
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          children: [
                            _buildOverviewRow(
                              'Latest Report',
                              _latestReport?['issue'] ?? 'No reports yet',
                              _latestReport?['username'] ?? 'System',
                            ),
                            const Divider(height: 1),
                            _buildOverviewRow(
                              'Last Update',
                              'System Refreshed',
                              _lastUpdate,
                            ),
                          ],
                        ),
                      ),
                    ],

                    // ── Admin Dashboard ──
                    if (isAdmin) ...[
                      // Summary Cards
                      StatCard(
                        title: 'Total Products',
                        value: _totalProducts.toString(),
                        icon: Icons.shopping_bag,
                        color: AppTheme.primaryGreen,
                        onTap: () async {
                          await Navigator.of(context).push(
                            MaterialPageRoute(
                              builder: (context) => const ProductsPage(),
                            ),
                          );
                          _loadDashboardData();
                        },
                      ),
                      StatCard(
                        title: 'Inventory Items',
                        value: _totalInventory.toString(),
                        icon: Icons.inventory_2,
                        color: AppTheme.info,
                        onTap: () async {
                          await Navigator.of(context).push(
                            MaterialPageRoute(
                              builder: (context) => const InventoryPage(),
                            ),
                          );
                          _loadDashboardData();
                        },
                      ),
                      StatCard(
                        title: 'Pending Maintenance',
                        value: _pendingMaintenance.toString(),
                        icon: Icons.build,
                        color: AppTheme.warning,
                        onTap: () async {
                          await Navigator.of(context).push(
                            MaterialPageRoute(
                              builder: (context) => const MaintenancePage(),
                            ),
                          );
                          _loadDashboardData();
                        },
                      ),

                      const SizedBox(height: 24),

                      // Recent Products
                      Text(
                        'Recent Products',
                        style: Theme.of(context).textTheme.titleLarge,
                      ),
                      const SizedBox(height: 12),
                      Card(
                        elevation: 0,
                        margin: EdgeInsets.zero,
                        shape: RoundedRectangleBorder(
                          borderRadius:
                              BorderRadius.circular(AppTheme.radiusMd),
                          side: BorderSide(
                            color: AppTheme.divider.withOpacity(0.5),
                          ),
                        ),
                        child: _recentProducts.isEmpty
                            ? const Padding(
                                padding: EdgeInsets.all(32.0),
                                child: Center(
                                  child: Text('No recent products found.'),
                                ),
                              )
                            : ListView.separated(
                                shrinkWrap: true,
                                physics: const NeverScrollableScrollPhysics(),
                                itemCount: _recentProducts.length,
                                separatorBuilder: (_, __) =>
                                    const Divider(height: 1),
                                itemBuilder: (context, index) {
                                  final product = _recentProducts[index];
                                  return ListTile(
                                    title: Text(
                                      product['product_name'] ?? 'Unknown',
                                      style: const TextStyle(
                                        fontWeight: FontWeight.w500,
                                      ),
                                    ),
                                    subtitle:
                                        Text('Qty: ${product["quantity"]}'),
                                    trailing: Text(
                                      '${AppConstants.currency}${(product["price"] as num).toStringAsFixed(2)}',
                                      style: const TextStyle(
                                        fontWeight: FontWeight.w600,
                                        color: AppTheme.primaryGreen,
                                      ),
                                    ),
                                  );
                                },
                              ),
                      ),

                      const SizedBox(height: 32),

                      // General Overview
                      Text(
                        'General Overview',
                        style: Theme.of(context).textTheme.titleLarge,
                      ),
                      const SizedBox(height: 12),
                      Card(
                        elevation: 0,
                        margin: EdgeInsets.zero,
                        shape: RoundedRectangleBorder(
                          borderRadius:
                              BorderRadius.circular(AppTheme.radiusMd),
                          side: BorderSide(
                            color: AppTheme.divider.withOpacity(0.5),
                          ),
                        ),
                        child: ListView(
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          children: [
                            _buildOverviewRow(
                              'Latest Report',
                              _latestReport?['issue'] ?? 'No reports yet',
                              _latestReport?['username'] ?? '-',
                            ),
                            const Divider(height: 1),
                            _buildOverviewRow(
                              'Most Active User',
                              _mostActiveUser != null
                                  ? '${_mostActiveUser!["report_count"]} reports submitted'
                                  : 'No user data yet',
                              _mostActiveUser?['username'] ?? '-',
                            ),
                            const Divider(height: 1),
                            _buildOverviewRow(
                              'Latest Product',
                              _latestProduct?['product_name'] ??
                                  'No products yet',
                              '-',
                            ),
                            const Divider(height: 1),
                            _buildOverviewRow(
                              'Last Update',
                              'System Refreshed',
                              _lastUpdate,
                            ),
                          ],
                        ),
                      ),
                    ],

                    const SizedBox(height: 32),
                  ],
                ),
              ),
            ),
    );
  }

  Widget _buildOverviewRow(String title, String details, String trailing) {
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(color: AppTheme.textSecondary, fontSize: 13),
          ),
          const SizedBox(height: 4),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Text(
                  details,
                  style: const TextStyle(fontWeight: FontWeight.w500),
                ),
              ),
              const SizedBox(width: 16),
              Text(
                trailing,
                style: const TextStyle(fontSize: 12),
                textAlign: TextAlign.right,
              ),
            ],
          ),
        ],
      ),
    );
  }
}
