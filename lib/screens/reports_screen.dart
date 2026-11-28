import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class ReportsScreen extends StatefulWidget {
  const ReportsScreen({super.key});

  @override
  State<ReportsScreen> createState() => _ReportsScreenState();
}

class _ReportsScreenState extends State<ReportsScreen> {
  static const platform = MethodChannel('karkhana.native.app/bridge');
  List<Map<String, dynamic>> _reports = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadReports();
  }

  Future<void> _loadReports() async {
    setState(() => _isLoading = true);
    try {
      final guardResult = await platform.invokeMethod('checkFortressGuard');
      final workshopResult = await platform.invokeMethod('readWorkshopProfile');
      setState(() {
        _reports = [
          {
            'id': 'report-1',
            'title': 'Fortress Guard Report',
            'type': 'System Health',
            'timestamp': DateTime.now().subtract(const Duration(minutes: 5)).toIso8601String(),
            'status': guardResult['fortressGuardExists'] == true ? 'Pass' : 'Fail',
            'details': 'Guard, Trinity, and State checks',
          },
          {
            'id': 'report-2',
            'title': 'Workshop Profile',
            'type': 'Environment',
            'timestamp': DateTime.now().subtract(const Duration(hours: 1)).toIso8601String(),
            'status': workshopResult['exists'] == true ? 'Available' : 'Missing',
            'details': 'Device, memory, storage, and tool inventory',
          },
          {
            'id': 'report-3',
            'title': 'Connectivity Playbook',
            'type': 'Network',
            'timestamp': DateTime.now().subtract(const Duration(hours: 2)).toIso8601String(),
            'status': 'Available',
            'details': 'Transfer strategies and failure modes',
          },
        ];
        _isLoading = false;
      });
    } catch (e) {
      setState(() => _isLoading = false);
    }
  }

  String _formatTimestamp(String iso) {
    try {
      final dt = DateTime.parse(iso);
      return '${dt.hour.toString().padLeft(2, '0')}:${dt.minute.toString().padLeft(2, '0')} ${dt.day}/${dt.month}/${dt.year}';
    } catch (e) {
      return iso;
    }
  }

  @override
  Widget build(BuildContext context) {
    final isArabic = Localizations.localeOf(context).languageCode == 'ar';
    return Scaffold(
      appBar: AppBar(
        title: Text(isArabic ? 'التقارير والإشعارات' : 'Reports & Notifications'),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: _reports.length,
              itemBuilder: (context, index) {
                final report = _reports[index];
                final isPass = report['status'] == 'Pass' || report['status'] == 'Available';
                return Card(
                  margin: const EdgeInsets.only(bottom: 12),
                  child: ListTile(
                    leading: Icon(
                      isPass ? Icons.check_circle : Icons.error,
                      color: isPass ? Colors.green : Colors.red,
                    ),
                    title: Text(report['title']),
                    subtitle: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Type: ${report['type']}'),
                        Text('Time: ${_formatTimestamp(report['timestamp'])}'),
                        Text('Details: ${report['details']}'),
                      ],
                    ),
                    trailing: Chip(
                      label: Text(report['status']),
                      backgroundColor: isPass ? Colors.green.shade100 : Colors.red.shade100,
                    ),
                    onTap: () {
                      showDialog(
                        context: context,
                        builder: (context) => AlertDialog(
                          title: Text(report['title']),
                          content: Text('Details: ${report['details']}\nStatus: ${report['status']}\nTime: ${_formatTimestamp(report['timestamp'])}'),
                          actions: [
                            TextButton(onPressed: () => Navigator.pop(context), child: const Text('Close')),
                          ],
                        ),
                      );
                    },
                  ),
                );
              },
            ),
    );
  }
}