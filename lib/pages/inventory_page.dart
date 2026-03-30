import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../core/app_theme.dart';
import '../data/database_helper.dart';
import '../models/inventory_item.dart';
import '../providers/auth_provider.dart';
import 'inventory_form_page.dart';

class InventoryPage extends StatefulWidget {
  const InventoryPage({super.key});

  @override
  State<InventoryPage> createState() => _InventoryPageState();
}

class _InventoryPageState extends State<InventoryPage> {
  final DatabaseHelper _dbHelper = DatabaseHelper();
  final TextEditingController _searchController = TextEditingController();

  List<InventoryItem> _items = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadInventory();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _loadInventory([String? search]) async {
    setState(() => _isLoading = true);
    final data = await _dbHelper.getInventory(search: search);
    setState(() {
      _items = data.map((map) => InventoryItem.fromMap(map)).toList();
      _isLoading = false;
    });
  }

  void _deleteItem(InventoryItem item) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Confirm Delete'),
        content: Text('Delete inventory item ${item.itemName}?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: AppTheme.danger),
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (confirm == true && item.id != null) {
      await _dbHelper.deleteInventoryItem(item.id!);
      _loadInventory(_searchController.text);
    }
  }

  void _navigateToAddEdit([InventoryItem? item]) async {
    final result = await Navigator.of(context).push(
      MaterialPageRoute(builder: (context) => InventoryFormPage(item: item)),
    );
    if (result == true) {
      _loadInventory(_searchController.text);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isAdmin = Provider.of<AuthProvider>(context).isAdmin;

    return Scaffold(
      backgroundColor: AppTheme.surface,
      appBar: AppBar(title: const Text('Inventory Overview')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: TextField(
              controller: _searchController,
              decoration: InputDecoration(
                hintText: 'Search items...',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: IconButton(
                  icon: const Icon(Icons.clear),
                  onPressed: () {
                    _searchController.clear();
                    _loadInventory();
                  },
                ),
              ),
              onChanged: (value) {
                // simple debounce or direct load
                _loadInventory(value);
              },
            ),
          ),
          Expanded(
            child: _isLoading
                ? const Center(child: CircularProgressIndicator())
                : _items.isEmpty
                ? const Center(child: Text('No inventory items found.'))
                : ListView.separated(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16.0,
                      vertical: 8.0,
                    ),
                    itemCount: _items.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 8),
                    itemBuilder: (context, index) {
                      final item = _items[index];

                      Color iconColor = AppTheme.success;
                      if (item.isOutOfStock) {
                        iconColor = AppTheme.danger;
                      } else if (item.isLowStock) {
                        iconColor = AppTheme.warning;
                      }

                      return Card(
                        child: ListTile(
                          leading: CircleAvatar(
                            backgroundColor: iconColor.withValues(alpha: 0.1),
                            child: Icon(
                              item.isOutOfStock
                                  ? Icons.error_outline
                                  : Icons.shopping_basket,
                              color: iconColor,
                            ),
                          ),
                          title: Text(
                            item.itemName,
                            style: const TextStyle(fontWeight: FontWeight.w600),
                          ),
                          subtitle: Text(
                            'Cat: ${item.category} | Loc: ${item.location}',
                          ),
                          trailing: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                crossAxisAlignment: CrossAxisAlignment.end,
                                children: [
                                  Text(
                                    isAdmin
                                        ? '${item.stock} in stock'
                                        : (item.isOutOfStock
                                            ? 'Out of Stock'
                                            : (item.isLowStock
                                                ? 'Low Stock'
                                                : 'In Stock')),
                                    style: TextStyle(
                                      fontWeight: FontWeight.bold,
                                      color: iconColor,
                                    ),
                                  ),
                                  if (isAdmin)
                                    Text(
                                      'Reorder: ${item.reorderLevel}',
                                      style: const TextStyle(
                                        fontSize: 10,
                                        color: AppTheme.textSecondary,
                                      ),
                                    ),
                                ],
                              ),
                              if (isAdmin)
                                PopupMenuButton<String>(
                                  onSelected: (value) {
                                    if (value == 'edit') {
                                      _navigateToAddEdit(item);
                                    } else if (value == 'delete') {
                                      _deleteItem(item);
                                    }
                                  },
                                  itemBuilder: (context) => [
                                    const PopupMenuItem(
                                      value: 'edit',
                                      child: Text('Edit'),
                                    ),
                                    const PopupMenuItem(
                                      value: 'delete',
                                      child: Text(
                                        'Delete',
                                        style: TextStyle(color: AppTheme.danger),
                                      ),
                                    ),
                                  ],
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
      floatingActionButton: isAdmin
          ? FloatingActionButton(
              onPressed: () => _navigateToAddEdit(),
              child: const Icon(Icons.add),
            )
          : null,
    );
  }
}
