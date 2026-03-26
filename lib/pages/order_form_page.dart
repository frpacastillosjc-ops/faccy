import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../core/app_theme.dart';
import '../models/product.dart';
import '../data/database_helper.dart';
import '../providers/auth_provider.dart';

class OrderFormPage extends StatefulWidget {
  const OrderFormPage({super.key});

  @override
  State<OrderFormPage> createState() => _OrderFormPageState();
}

class _OrderFormPageState extends State<OrderFormPage> {
  final DatabaseHelper _dbHelper = DatabaseHelper();
  List<Product> _availableProducts = [];
  final List<Map<String, dynamic>> _selectedItems = [];

  bool _isLoading = true;
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    _loadProducts();
  }

  Future<void> _loadProducts() async {
    final data = await _dbHelper.getAllProducts();
    setState(() {
      _availableProducts = data.map((map) => Product.fromMap(map)).toList();
      _isLoading = false;
    });
  }

  void _addItem() {
    if (_availableProducts.isEmpty) return;

    setState(() {
      _selectedItems.add({'product': _availableProducts.first, 'quantity': 1});
    });
  }

  void _removeItem(int index) {
    setState(() {
      _selectedItems.removeAt(index);
    });
  }

  double get totalAmount {
    double total = 0;
    for (var item in _selectedItems) {
      final product = item['product'] as Product;
      final quantity = item['quantity'] as int;
      total += product.price * quantity;
    }
    return total;
  }

  Future<void> _saveOrder() async {
    if (_selectedItems.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please add at least one item to the order.'),
        ),
      );
      return;
    }

    setState(() => _isSaving = true);

    try {
      final userId = Provider.of<AuthProvider>(
        context,
        listen: false,
      ).currentUser?.id;
      if (userId == null) throw Exception('User not logged in');

      final orderDate = DateTime.now().toIso8601String().split('T').first;

      final itemsToInsert = _selectedItems.map((item) {
        final product = item['product'] as Product;
        return {
          'product_id': product.id,
          'quantity': item['quantity'],
          'price': product.price, // Save price at time of order
        };
      }).toList();

      await _dbHelper.insertOrder(
        userId: userId,
        orderDate: orderDate,
        items: itemsToInsert,
      );

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Order created successfully')),
      );
      Navigator.of(context).pop(true);
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Error saving order: \$e')));
      setState(() => _isSaving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('New Purchase Order')),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : Column(
              children: [
                Expanded(
                  child: _selectedItems.isEmpty
                      ? const Center(
                          child: Text('No items added yet. Click + to add.'),
                        )
                      : ListView.separated(
                          padding: const EdgeInsets.all(16.0),
                          itemCount: _selectedItems.length,
                          separatorBuilder: (_, __) =>
                              const SizedBox(height: 16),
                          itemBuilder: (context, index) {
                            final item = _selectedItems[index];
                            final product = item['product'] as Product;
                            final quantity = item['quantity'] as int;

                            return Card(
                              elevation: 2,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(
                                  AppTheme.radiusMd,
                                ),
                              ),
                              child: Padding(
                                padding: const EdgeInsets.all(12.0),
                                child: Column(
                                  children: [
                                    Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.spaceBetween,
                                      children: [
                                        Text(
                                          'Item \${index + 1}',
                                          style: const TextStyle(
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                        IconButton(
                                          icon: const Icon(
                                            Icons.close,
                                            color: AppTheme.danger,
                                          ),
                                          onPressed: () => _removeItem(index),
                                          padding: EdgeInsets.zero,
                                          constraints: const BoxConstraints(),
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 8),
                                    DropdownButtonFormField<Product>(
                                      decoration: const InputDecoration(
                                        labelText: 'Product',
                                      ),
                                      value:
                                          _availableProducts.contains(product)
                                          ? product
                                          : _availableProducts.first,
                                      items: _availableProducts.map((p) {
                                        return DropdownMenuItem(
                                          value: p,
                                          child: Text(
                                            '\${p.productName} (\$\${p.price.toStringAsFixed(2)})',
                                          ),
                                        );
                                      }).toList(),
                                      onChanged: (val) {
                                        if (val != null) {
                                          setState(
                                            () =>
                                                _selectedItems[index]['product'] =
                                                    val,
                                          );
                                        }
                                      },
                                    ),
                                    const SizedBox(height: 16),
                                    TextFormField(
                                      initialValue: quantity.toString(),
                                      decoration: const InputDecoration(
                                        labelText: 'Quantity',
                                      ),
                                      keyboardType: TextInputType.number,
                                      onChanged: (val) {
                                        setState(() {
                                          _selectedItems[index]['quantity'] =
                                              int.tryParse(val) ?? 1;
                                        });
                                      },
                                    ),
                                    const SizedBox(height: 8),
                                    Align(
                                      alignment: Alignment.centerRight,
                                      child: Text(
                                        'Subtotal: \$ \${(product.price * quantity).toStringAsFixed(2)}',
                                        style: const TextStyle(
                                          fontWeight: FontWeight.w600,
                                          color: AppTheme.primaryGreen,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            );
                          },
                        ),
                ),
                Container(
                  padding: const EdgeInsets.all(16.0),
                  decoration: BoxDecoration(
                    color: AppTheme.surface,
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.1),
                        blurRadius: 10,
                        offset: const Offset(0, -5),
                      ),
                    ],
                  ),
                  child: Column(
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text(
                            'Total Amount:',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          Text(
                            '\$ \${totalAmount.toStringAsFixed(2)}',
                            style: const TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                              color: AppTheme.primaryGreenDark,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      SizedBox(
                        width: double.infinity,
                        height: 50,
                        child: ElevatedButton(
                          onPressed: _isSaving ? null : _saveOrder,
                          child: _isSaving
                              ? const SizedBox(
                                  width: 24,
                                  height: 24,
                                  child: CircularProgressIndicator(
                                    color: Colors.white,
                                    strokeWidth: 2,
                                  ),
                                )
                              : const Text('Save Order'),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
      floatingActionButton: FloatingActionButton(
        onPressed: _addItem,
        child: const Icon(Icons.add),
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.endFloat,
    );
  }
}
