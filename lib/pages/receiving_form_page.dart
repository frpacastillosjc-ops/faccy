import 'package:flutter/material.dart';
import '../data/database_helper.dart';

class ReceivingFormPage extends StatefulWidget {
  const ReceivingFormPage({super.key});

  @override
  State<ReceivingFormPage> createState() => _ReceivingFormPageState();
}

class _ReceivingFormPageState extends State<ReceivingFormPage> {
  final _formKey = GlobalKey<FormState>();
  final _documentNoController = TextEditingController();
  final _dateController = TextEditingController();
  final _receivedFromController = TextEditingController();
  final _facilityToController = TextEditingController();
  final _totalItemsController = TextEditingController();
  final _totalCostController = TextEditingController();
  bool _isLoading = false;

  final DatabaseHelper _dbHelper = DatabaseHelper();

  @override
  void initState() {
    super.initState();
    _documentNoController.text =
        'DOC-${DateTime.now().millisecondsSinceEpoch.toString().substring(5)}';
    _dateController.text = DateTime.now().toIso8601String().split('T').first;
  }

  @override
  void dispose() {
    _documentNoController.dispose();
    _dateController.dispose();
    _receivedFromController.dispose();
    _facilityToController.dispose();
    _totalItemsController.dispose();
    _totalCostController.dispose();
    super.dispose();
  }

  void _saveRecord() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    final data = {
      'document_no': _documentNoController.text.trim(),
      'date_received': _dateController.text.trim(),
      'received_from': _receivedFromController.text.trim(),
      'facility_to': _facilityToController.text.trim(),
      'total_items': int.tryParse(_totalItemsController.text) ?? 0,
      'total_cost': double.tryParse(_totalCostController.text) ?? 0.0,
      'status': 'Completed',
    };

    await _dbHelper.insertReceivingRecord(data);

    if (!mounted) return;
    Navigator.of(context).pop(true);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('New Receiving Record')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              TextFormField(
                controller: _documentNoController,
                decoration: const InputDecoration(labelText: 'Document No.'),
                validator: (value) =>
                    value == null || value.trim().isEmpty ? 'Required' : null,
              ),
              const SizedBox(height: 16),

              TextFormField(
                controller: _dateController,
                decoration: const InputDecoration(
                  labelText: 'Date Received',
                  suffixIcon: Icon(Icons.calendar_today),
                ),
                readOnly: true,
                onTap: () async {
                  final date = await showDatePicker(
                    context: context,
                    initialDate: DateTime.now(),
                    firstDate: DateTime(2000),
                    lastDate: DateTime(2100),
                  );
                  if (date != null) {
                    setState(() {
                      _dateController.text = date
                          .toIso8601String()
                          .split('T')
                          .first;
                    });
                  }
                },
              ),
              const SizedBox(height: 16),

              TextFormField(
                controller: _receivedFromController,
                decoration: const InputDecoration(
                  labelText: 'Received From (Supplier)',
                ),
                validator: (value) =>
                    value == null || value.trim().isEmpty ? 'Required' : null,
              ),
              const SizedBox(height: 16),

              TextFormField(
                controller: _facilityToController,
                decoration: const InputDecoration(labelText: 'Facility To'),
                validator: (value) =>
                    value == null || value.trim().isEmpty ? 'Required' : null,
              ),
              const SizedBox(height: 16),

              Row(
                children: [
                  Expanded(
                    child: TextFormField(
                      controller: _totalItemsController,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(
                        labelText: 'Total Items',
                      ),
                      validator: (value) =>
                          value == null || value.trim().isEmpty
                          ? 'Required'
                          : null,
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: TextFormField(
                      controller: _totalCostController,
                      keyboardType: const TextInputType.numberWithOptions(
                        decimal: true,
                      ),
                      decoration: const InputDecoration(
                        labelText: 'Total Cost',
                      ),
                      validator: (value) =>
                          value == null || value.trim().isEmpty
                          ? 'Required'
                          : null,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 32),

              SizedBox(
                height: 50,
                child: ElevatedButton(
                  onPressed: _isLoading ? null : _saveRecord,
                  child: _isLoading
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(
                            color: Colors.white,
                            strokeWidth: 2,
                          ),
                        )
                      : const Text('Save Record'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
