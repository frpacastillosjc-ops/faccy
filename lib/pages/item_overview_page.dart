import 'package:flutter/material.dart';
import '../core/app_theme.dart';
import '../data/database_helper.dart';

class ItemOverviewPage extends StatefulWidget {
  const ItemOverviewPage({super.key});

  @override
  State<ItemOverviewPage> createState() => _ItemOverviewPageState();
}

class _ItemOverviewPageState extends State<ItemOverviewPage> {
  final DatabaseHelper _dbHelper = DatabaseHelper();
  List<Map<String, dynamic>> _items = [];
  bool _isLoading = true;

  int _totalItems = 0;
  int _lowStock = 0;
  int _outOfStock = 0;

  @override
  void initState() {
    super.initState();
    _loadOverview();
  }

  Future<void> _loadOverview() async {
    setState(() => _isLoading = true);

    _totalItems = await _dbHelper.getInventoryItemCount();
    _lowStock = await _dbHelper.getLowStockCount();
    _outOfStock = await _dbHelper.getOutOfStockCount();

    final data = await _dbHelper.getInventory();

    setState(() {
      _items = data;
      _isLoading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.surface,
      appBar: AppBar(
        title: const Text('Item Overview Details'),
        actions: [
          IconButton(icon: const Icon(Icons.refresh), onPressed: _loadOverview),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : Column(
              children: [
                Container(
                  padding: const EdgeInsets.all(16.0),
                  color: AppTheme.primaryGreen.withOpacity(0.05),
                  child: Row(
                    children: [
                      _buildStatCard('Total Items', _totalItems, AppTheme.info),
                      const SizedBox(width: 8),
                      _buildStatCard('Low Stock', _lowStock, AppTheme.warning),
                      const SizedBox(width: 8),
                      _buildStatCard(
                        'Out of Stock',
                        _outOfStock,
                        AppTheme.danger,
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: ListView.separated(
                    padding: const EdgeInsets.all(16.0),
                    itemCount: _items.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 8),
                    itemBuilder: (context, index) {
                      final item = _items[index];
                      final stock = item['stock'] as int;
                      final reorder = item['reorder_level'] as int;

                      Color statusColor = AppTheme.success;
                      String statusText = 'IN STOCK';
                      if (stock <= 0) {
                        statusColor = AppTheme.danger;
                        statusText = 'OUT OF STOCK';
                      } else if (stock <= reorder) {
                        statusColor = AppTheme.warning;
                        statusText = 'LOW STOCK';
                      }

                      return Card(
                        child: ListTile(
                          title: Text(
                            item['item_name'],
                            style: const TextStyle(fontWeight: FontWeight.w600),
                          ),
                          subtitle: Text('Category: ${item['category']}'),
                          trailing: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              Text(
                                '$stock units',
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 16,
                                ),
                              ),
                              Text(
                                statusText,
                                style: TextStyle(
                                  fontSize: 10,
                                  fontWeight: FontWeight.bold,
                                  color: statusColor,
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),
    );
  }

  Widget _buildStatCard(String label, int count, Color color) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 16.0, horizontal: 8.0),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(AppTheme.radiusMd),
          border: Border.all(color: color.withOpacity(0.3)),
          boxShadow: [
            BoxShadow(
              color: color.withOpacity(0.1),
              blurRadius: 4,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          children: [
            Text(
              count.toString(),
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: color,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              label,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 11,
                color: AppTheme.textSecondary,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
