import 'package:flutter/material.dart';
import '../core/app_theme.dart';
import '../models/receiving_record.dart';
import '../data/database_helper.dart';
import 'receiving_form_page.dart';

class ReceivingPage extends StatefulWidget {
  const ReceivingPage({super.key});

  @override
  State<ReceivingPage> createState() => _ReceivingPageState();
}

class _ReceivingPageState extends State<ReceivingPage> {
  final DatabaseHelper _dbHelper = DatabaseHelper();
  List<ReceivingRecord> _records = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadRecords();
  }

  Future<void> _loadRecords() async {
    setState(() => _isLoading = true);
    final data = await _dbHelper.getReceivingRecords();
    setState(() {
      _records = data.map((map) => ReceivingRecord.fromMap(map)).toList();
      _isLoading = false;
    });
  }

  void _addRecord() async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const ReceivingFormPage()),
    );
    if (result == true) {
      _loadRecords();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.surface,
      appBar: AppBar(
        title: const Text('Receiving Log'),
        actions: [
          IconButton(icon: const Icon(Icons.refresh), onPressed: _loadRecords),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _records.isEmpty
          ? const Center(child: Text('No receiving records found.'))
          : ListView.separated(
              padding: const EdgeInsets.all(16.0),
              itemCount: _records.length,
              separatorBuilder: (_, __) => const SizedBox(height: 8),
              itemBuilder: (context, index) {
                final record = _records[index];
                return Card(
                  child: ListTile(
                    leading: CircleAvatar(
                      backgroundColor: AppTheme.info.withOpacity(0.1),
                      child: const Icon(
                        Icons.arrow_downward,
                        color: AppTheme.info,
                      ),
                    ),
                    title: Text(
                      'Doc #${record.documentNo}',
                      style: const TextStyle(fontWeight: FontWeight.w600),
                    ),
                    subtitle: Text(
                      'From: ${record.receivedFrom} | To: ${record.facilityTo}',
                    ),
                    trailing: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text(
                          record.dateReceived.split('T').first,
                          style: const TextStyle(fontSize: 12),
                        ),
                        Text(
                          '${record.totalItems} items',
                          style: const TextStyle(
                            fontSize: 10,
                            color: AppTheme.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
      floatingActionButton: FloatingActionButton(
        onPressed: _addRecord, // Will be wired up
        child: const Icon(Icons.add),
      ),
    );
  }
}
