import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class AutomationScreen extends StatefulWidget {
  const AutomationScreen({super.key});

  @override
  State<AutomationScreen> createState() => _AutomationScreenState();
}

class _AutomationScreenState extends State<AutomationScreen> {
  static const platform = MethodChannel('karkhana.native.app/bridge');
  List<Map<String, dynamic>> _jobs = [];
  bool _isLoading = true;
  final _jobNameController = TextEditingController();
  final _commandController = TextEditingController();
  final _argsController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _loadJobs();
  }

  Future<void> _loadJobs() async {
    setState(() => _isLoading = true);
    try {
      final result = await platform.invokeMethod('runGitHubSync', {
        'repo': 'Tarek344455/karkhana-native',
        'action': 'status',
        'timeoutSec': 30,
      });
      setState(() {
        _jobs = [
          {
            'id': 'job-1',
            'name': 'Fortress Guard',
            'command': 'python3 tools/fortress_guard.py',
            'schedule': 'Every 30 min',
            'status': result['success'] == true ? 'Active' : 'Inactive',
            'lastRun': '2 min ago',
          },
          {
            'id': 'job-2',
            'name': 'Trinity Check',
            'command': 'python3 tools/trinity.py status',
            'schedule': 'Every hour',
            'status': 'Active',
            'lastRun': '45 min ago',
          },
          {
            'id': 'job-3',
            'name': 'Kashkool Savior Sync',
            'command': 'python3 tools/kashkool_studio.py --role Plan',
            'schedule': 'Daily 02:00',
            'status': 'Pending',
            'lastRun': 'Never',
          },
        ];
        _isLoading = false;
      });
    } catch (e) {
      setState(() => _isLoading = false);
    }
  }

  void _showAddJobDialog() {
    _jobNameController.clear();
    _commandController.clear();
    _argsController.clear();
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Add New Job'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(controller: _jobNameController, decoration: const InputDecoration(labelText: 'Job Name')),
            TextField(controller: _commandController, decoration: const InputDecoration(labelText: 'Command')),
            TextField(controller: _argsController, decoration: const InputDecoration(labelText: 'Arguments (comma separated)')),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () {
              setState(() {
                _jobs.add({
                  'id': 'job-${_jobs.length + 1}',
                  'name': _jobNameController.text,
                  'command': _commandController.text,
                  'schedule': 'Manual',
                  'status': 'Pending',
                  'lastRun': 'Never',
                });
              });
              Navigator.pop(context);
            },
            child: const Text('Add'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isArabic = Localizations.localeOf(context).languageCode == 'ar';
    return Scaffold(
      appBar: AppBar(
        title: Text(isArabic ? 'الأتمتة والوظائف' : 'Automation & Jobs'),
        actions: [
          IconButton(
            icon: const Icon(Icons.add),
            onPressed: _showAddJobDialog,
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : ListView.builder(
              itemCount: _jobs.length,
              itemBuilder: (context, index) {
                final job = _jobs[index];
                final isActive = job['status'] == 'Active';
                return Card(
                  margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  child: ListTile(
                    leading: Icon(isActive ? Icons.check_circle : Icons.schedule, color: isActive ? Colors.green : Colors.orange),
                    title: Text(job['name']),
                    subtitle: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(job['command']),
                        Text('Schedule: ${job['schedule']}'),
                        Text('Last run: ${job['lastRun']}'),
                      ],
                    ),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        IconButton(
                          icon: Icon(isActive ? Icons.pause : Icons.play_arrow),
                          onPressed: () {
                            setState(() {
                              job['status'] = isActive ? 'Paused' : 'Active';
                            });
                          },
                        ),
                        IconButton(
                          icon: const Icon(Icons.delete),
                          onPressed: () {
                            setState(() {
                              _jobs.removeAt(index);
                            });
                          },
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
      floatingActionButton: FloatingActionButton(
        onPressed: _showAddJobDialog,
        child: const Icon(Icons.add),
      ),
    );
  }
}