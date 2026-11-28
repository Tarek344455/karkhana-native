import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class OpenCodeSessionsScreen extends StatefulWidget {
  const OpenCodeSessionsScreen({super.key});

  @override
  State<OpenCodeSessionsScreen> createState() => _OpenCodeSessionsScreenState();
}

class _OpenCodeSessionsScreenState extends State<OpenCodeSessionsScreen> {
  static const platform = MethodChannel('karkhana.native.app/bridge');
  List<Map<String, dynamic>> _sessions = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadSessions();
  }

  Future<void> _loadSessions() async {
    setState(() => _isLoading = true);
    try {
      final result = await platform.invokeMethod('runGitHubSync', {
        'repo': 'Tarek344455/karkhana-native',
        'action': 'status',
        'timeoutSec': 30,
      });
      setState(() {
        _sessions = [
          {
            'id': 'session-1',
            'name': 'OpenCode Main',
            'status': result['success'] == true ? 'Active' : 'Unavailable',
            'port': '8888',
            'model': 'nemotron',
          },
        ];
        _isLoading = false;
      });
    } catch (e) {
      setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isArabic = Localizations.localeOf(context).languageCode == 'ar';
    return Scaffold(
      appBar: AppBar(title: Text(isArabic ? 'جلسات OpenCode' : 'OpenCode Sessions')),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : ListView.builder(
              itemCount: _sessions.length,
              itemBuilder: (context, index) {
                final session = _sessions[index];
                final isActive = session['status'] == 'Active';
                return Card(
                  margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  child: ListTile(
                    leading: Icon(isActive ? Icons.check_circle : Icons.error, color: isActive ? Colors.green : Colors.red),
                    title: Text(session['name']),
                    subtitle: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Model: ${session['model']}'),
                        Text('Port: ${session['port']}'),
                      ],
                    ),
                    trailing: Chip(
                      label: Text(session['status']),
                      backgroundColor: isActive ? Colors.green.shade100 : Colors.red.shade100,
                    ),
                    onTap: () {},
                  ),
                );
              },
            ),
    );
  }
}