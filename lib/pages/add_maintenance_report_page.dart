import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../data/database_helper.dart';
import '../providers/auth_provider.dart';

class AddMaintenanceReportPage extends StatefulWidget {
  const AddMaintenanceReportPage({super.key});

  @override
  State<AddMaintenanceReportPage> createState() =>
      _AddMaintenanceReportPageState();
}

class _AddMaintenanceReportPageState extends State<AddMaintenanceReportPage> {
  final _formKey = GlobalKey<FormState>();
  final _issueController = TextEditingController();
  final _locationController = TextEditingController();
  bool _isLoading = false;

  final DatabaseHelper _dbHelper = DatabaseHelper();

  @override
  void dispose() {
    _issueController.dispose();
    _locationController.dispose();
    super.dispose();
  }

  void _submitReport() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    final username =
        Provider.of<AuthProvider>(
          context,
          listen: false,
        ).currentUser?.username ??
        'unknown';

    final data = {
      'username': username,
      'issue': _issueController.text.trim(),
      'location': _locationController.text.trim(),
      'status': 'pending',
    };

    await _dbHelper.insertMaintenanceReport(data);

    if (!mounted) return;
    Navigator.of(context).pop(true);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Report an Issue')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              TextFormField(
                controller: _locationController,
                decoration: const InputDecoration(
                  labelText: 'Location/Facility',
                ),
                validator: (value) =>
                    value == null || value.trim().isEmpty ? 'Required' : null,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _issueController,
                maxLines: 4,
                decoration: const InputDecoration(
                  labelText: 'Describe the Issue',
                ),
                validator: (value) =>
                    value == null || value.trim().isEmpty ? 'Required' : null,
              ),
              const SizedBox(height: 32),
              SizedBox(
                height: 50,
                child: ElevatedButton(
                  onPressed: _isLoading ? null : _submitReport,
                  child: _isLoading
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(
                            color: Colors.white,
                            strokeWidth: 2,
                          ),
                        )
                      : const Text('Submit Report'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
