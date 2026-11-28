import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class WorkspaceScreen extends StatefulWidget {
  const WorkspaceScreen({super.key});

  @override
  State<WorkspaceScreen> createState() => _WorkspaceScreenState();
}

class _WorkspaceScreenState extends State<WorkspaceScreen> {
  static const platform = MethodChannel('karkhana.native.app/bridge');
  List<Map<String, dynamic>> _projects = [];
  String _activeProject = '';
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadProjects();
  }

  Future<void> _loadProjects() async {
    setState(() => _isLoading = true);
    try {
      final result = await platform.invokeMethod('listVault', {
        'path': '/mnt/sdcard/opencode/karkhana/products',
      });
      setState(() {
        if (result['exists'] == true) {
          _projects = List<Map<String, dynamic>>.from(result['items'])
              .where((item) => item['isDirectory'] == true)
              .map((item) => {
                    'id': item['name'],
                    'name': item['name'],
                    'path': item['path'],
                    'isActive': false,
                  })
              .toList();
        }
        _activeProject = _projects.isNotEmpty ? _projects.first['id'] : '';
        _isLoading = false;
      });
    } catch (e) {
      setState(() => _isLoading = false);
    }
  }

  void _setActiveProject(String projectId) {
    setState(() {
      for (var p in _projects) {
        p['isActive'] = p['id'] == projectId;
      }
      _activeProject = projectId;
    });
  }

  @override
  Widget build(BuildContext context) {
    final isArabic = Localizations.localeOf(context).languageCode == 'ar';
    return Scaffold(
      appBar: AppBar(
        title: Text(isArabic ? 'إدارة المشاريع ومساحة العمل' : 'Projects & Workspace'),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _projects.isEmpty
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(Icons.folder_off, size: 64, color: Colors.grey),
                      const SizedBox(height: 16),
                      Text(isArabic ? 'لم يتم العثور على مشاريع' : 'No projects found'),
                    ],
                  ),
                )
              : ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: _projects.length,
                  itemBuilder: (context, index) {
                    final project = _projects[index];
                    final isActive = project['isActive'] == true;
                    return Card(
                      margin: const EdgeInsets.only(bottom: 12),
                      color: isActive ? Theme.of(context).colorScheme.primaryContainer : null,
                      child: ListTile(
                        leading: Icon(Icons.code, color: isActive ? Theme.of(context).colorScheme.onPrimaryContainer : null),
                        title: Text(project['name']),
                        subtitle: Text(project['path']),
                        trailing: isActive
                            ? Chip(
                                label: Text(isArabic ? 'نشط' : 'Active'),
                                backgroundColor: Theme.of(context).colorScheme.primary,
                                labelStyle: TextStyle(color: Theme.of(context).colorScheme.onPrimary),
                              )
                            : TextButton(
                                onPressed: () => _setActiveProject(project['id']),
                                child: Text(isArabic ? 'تفعيل' : 'Activate'),
                              ),
                        onTap: () => _setActiveProject(project['id']),
                      ),
                    );
                  },
                ),
    );
  }
}