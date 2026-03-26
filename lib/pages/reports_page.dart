import 'package:flutter/material.dart';
import '../core/app_theme.dart';
import '../data/database_helper.dart';

class ReportsPage extends StatelessWidget {
  const ReportsPage({super.key});

  @override
  Widget build(BuildContext context) {
    // A placeholder for the reports functionality from PHP, which usually just
    // aggregates data into tables or exports to PDF/Excel. Since Flutter mobile
    // requires specific libraries for PDF generation, we provide the UI links here.
    return Scaffold(
      backgroundColor: AppTheme.surface,
      appBar: AppBar(title: const Text('System Reports')),
      body: ListView(
        padding: const EdgeInsets.all(16.0),
        children: [
          _buildReportTile(
            context,
            'Inventory Report',
            'View and export total inventory status and valuation',
            Icons.inventory_2,
          ),
          _buildReportTile(
            context,
            'Product Report',
            'View and export product lists and categories',
            Icons.shopping_bag,
          ),
          _buildReportTile(
            context,
            'Order History Report',
            'View and export purchase order history',
            Icons.list_alt,
          ),
          _buildReportTile(
            context,
            'Maintenance Logs Report',
            'View and export maintenance logs and user activity',
            Icons.build,
          ),
        ],
      ),
    );
  }

  Widget _buildReportTile(
    BuildContext context,
    String title,
    String subtitle,
    IconData icon,
  ) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12.0),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: AppTheme.primaryGreen.withOpacity(0.1),
          child: Icon(icon, color: AppTheme.primaryGreen),
        ),
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
        subtitle: Text(subtitle, style: const TextStyle(fontSize: 12)),
        trailing: ElevatedButton(
          style: ElevatedButton.styleFrom(
            backgroundColor: AppTheme.primaryGreen,
            foregroundColor: Colors.white,
            padding: const EdgeInsets.symmetric(horizontal: 16),
          ),
          onPressed: () {
            _generateReport(context, title);
          },
          child: const Text('Generate'),
        ),
      ),
    );
  }

  void _generateReport(BuildContext context, String title) async {
    final db = DatabaseHelper();
    String reportData = '';

    if (title.contains('Inventory')) {
      final items = await db.getInventoryReport();
      reportData = items
          .map(
            (e) =>
                'Category: ${e['category']}, Qty: ${e['total_quantity']}, Val: \$${e['total_value']}',
          )
          .join('\n');
    } else if (title.contains('Product')) {
      final items = await db.getProductsReport();
      reportData = items
          .map(
            (e) =>
                '${e['product_name']} (${e['category']}) - Qty: ${e['quantity']}',
          )
          .join('\n');
    } else if (title.contains('Order')) {
      final items = await db.getOrdersReport();
      reportData = items
          .map(
            (e) =>
                'Order #${e['id']} Date: ${e['order_date']}\n  Item: ${e['product_name']} x${e['quantity']}',
          )
          .join('\n\n');
    } else if (title.contains('Maintenance')) {
      final items = await db.getMaintenanceReport();
      reportData = items
          .map(
            (e) =>
                'Reporter: ${e['username'] ?? 'Unknown'} - Status: ${e['status'].toString().toUpperCase()}\n  Issue: ${e['issue']}',
          )
          .join('\n\n');
    }

    if (!context.mounted) return;

    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: Text('Generated $title'),
        content: SingleChildScrollView(
          child: Text(reportData.isEmpty ? 'No data' : reportData),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }
}
