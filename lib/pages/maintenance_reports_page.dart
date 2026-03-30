import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../core/app_theme.dart';
import '../data/database_helper.dart';
import '../providers/auth_provider.dart';
import 'add_maintenance_report_page.dart';

class MaintenanceReportsPage extends StatefulWidget {
  const MaintenanceReportsPage({super.key});

  @override
  State<MaintenanceReportsPage> createState() => _MaintenanceReportsPageState();
}

class _MaintenanceReportsPageState extends State<MaintenanceReportsPage> {
  final DatabaseHelper _dbHelper = DatabaseHelper();
  List<Map<String, dynamic>> _reports = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadReports();
  }

  Future<void> _loadReports() async {
    setState(() => _isLoading = true);
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    final isAdmin = authProvider.isAdmin;
    final username = authProvider.currentUser?.username ?? '';

    List<Map<String, dynamic>> data;
    if (isAdmin) {
      data = await _dbHelper.getMaintenanceReports();
    } else {
      data = await _dbHelper.getMaintenanceReportsByUser(username);
    }

    setState(() {
      _reports = data;
      _isLoading = false;
    });
  }

  void _updateStatus(int reportId, String newStatus) async {
    await _dbHelper.updateMaintenanceReportStatus(reportId, newStatus);
    _loadReports();
  }

  @override
  Widget build(BuildContext context) {
    final isAdmin = Provider.of<AuthProvider>(context).isAdmin;

    return Scaffold(
      backgroundColor: AppTheme.surface,
      appBar: AppBar(
        title: Text(
          isAdmin ? 'Admin Maintenance Reports' : 'Maintenance Reports',
        ),
        actions: [
          IconButton(icon: const Icon(Icons.refresh), onPressed: _loadReports),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () async {
          final result = await Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const AddMaintenanceReportPage()),
          );
          if (result == true) _loadReports();
        },
        child: const Icon(Icons.add),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _reports.isEmpty
          ? const Center(child: Text('No reports exist.'))
          : ListView.separated(
              padding: const EdgeInsets.all(16.0),
              itemCount: _reports.length,
              separatorBuilder: (_, __) => const SizedBox(height: 8),
              itemBuilder: (context, index) {
                final report = _reports[index];
                final String status = report['status'];

                Color statusColor = AppTheme.warning;
                if (status == 'done') statusColor = AppTheme.success;
                if (status == 'pending') statusColor = AppTheme.danger;

                return Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              'Report #${report['id']}',
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 4,
                              ),
                              decoration: BoxDecoration(
                                color: statusColor.withOpacity(0.1),
                                borderRadius: BorderRadius.circular(
                                  AppTheme.radiusSm,
                                ),
                                border: Border.all(
                                  color: statusColor.withOpacity(0.3),
                                ),
                              ),
                              child: Text(
                                status.toUpperCase(),
                                style: TextStyle(
                                  fontSize: 10,
                                  color: statusColor,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'Reporter: ${report['username'] ?? 'Unknown'}',
                          style: const TextStyle(fontWeight: FontWeight.w500),
                        ),
                        const SizedBox(height: 4),
                        Text('Issue: ${report['issue']}'),
                        const SizedBox(height: 4),
                        Text(
                          'Location: ${report['location']}',
                          style: const TextStyle(color: AppTheme.textSecondary),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Date: ${report['timestamp']}',
                          style: const TextStyle(
                            fontSize: 12,
                            color: AppTheme.textSecondary,
                          ),
                        ),

                        if (isAdmin) ...[
                          const SizedBox(height: 12),
                          const Divider(height: 1),
                          const SizedBox(height: 8),

                          Row(
                            mainAxisAlignment: MainAxisAlignment.end,
                            children: [
                              const Text(
                                'Update Status: ',
                                style: TextStyle(fontSize: 12),
                              ),
                              DropdownButton<String>(
                                value: status,
                                isDense: true,
                                underline: const SizedBox(),
                                style: const TextStyle(
                                  fontSize: 12,
                                  color: AppTheme.primaryGreen,
                                ),
                                items: ['pending', 'in_progress', 'done'].map((
                                  s,
                                ) {
                                  return DropdownMenuItem(
                                    value: s,
                                    child: Text(s.toUpperCase()),
                                  );
                                }).toList(),
                                onChanged: (val) {
                                  if (val != null && val != status) {
                                    _updateStatus(report['id'], val);
                                  }
                                },
                              ),
                            ],
                          ),
                        ],
                      ],
                    ),
                  ),
                );
              },
            ),
    );
  }
}
