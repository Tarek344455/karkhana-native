import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'screens/automation_screen.dart';
import 'screens/reports_screen.dart';
import 'screens/workspace_screen.dart';
import 'screens/opencode_sessions_screen.dart';
import 'screens/terminal_screen.dart';
import 'screens/ai_workspace_screen.dart';

void main() {
  runApp(const KarkhanaApp());
}

class KarkhanaApp extends StatelessWidget {
  const KarkhanaApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'KARKHANA Native',
      supportedLocales: const [
        Locale('en', ''),
        Locale('ar', ''),
      ],
      localizationsDelegates: const [],
      locale: const Locale('ar', ''),
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.indigo),
        useMaterial3: true,
      ),
      home: const HomeScreen(),
    );
  }
}

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  static const platform = MethodChannel('karkhana.native.app/bridge');
  int _selectedIndex = 0;
  Map<String, dynamic> _termuxStatus = {};
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _checkTermux();
  }

  Future<void> _checkTermux() async {
    try {
      final result = await platform.invokeMethod('checkTermux');
      setState(() {
        _termuxStatus = Map<String, dynamic>.from(result as Map);
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _isLoading = false;
      });
    }
  }

  Future<void> _requestStoragePermission() async {
    try {
      await platform.invokeMethod('requestStoragePermission');
    } catch (e) {
      debugPrint('Storage permission error: $e');
    }
  }

  Future<void> _requestTermuxPermission() async {
    try {
      await platform.invokeMethod('requestTermuxPermission');
    } catch (e) {
      debugPrint('Termux permission error: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    final isArabic = Localizations.localeOf(context).languageCode == 'ar';
    return Directionality(
      textDirection: isArabic ? TextDirection.rtl : TextDirection.ltr,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('KARKHANA Native'),
          actions: [
            IconButton(
              icon: const Icon(Icons.refresh),
              onPressed: _checkTermux,
            ),
            IconButton(
              icon: const Icon(Icons.settings),
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const SettingsScreen()),
                );
              },
            ),
          ],
        ),
        body: _isLoading
            ? const Center(child: CircularProgressIndicator())
            : Scaffold(
                drawer: _buildDrawer(),
                body: IndexedStack(
                  index: _selectedIndex,
                  children: [
                    _buildDashboard(),
                    const FileManagerScreen(),
                    const SystemMonitorScreen(),
                    const TerminalScreen(),
                    const SettingsScreen(),
                  ],
                ),
                bottomNavigationBar: NavigationBar(
                  selectedIndex: _selectedIndex,
                  onDestinationSelected: (index) => setState(() => _selectedIndex = index),
                  destinations: const [
                    NavigationDestination(
                      icon: Icon(Icons.dashboard),
                      label: 'الرئيسية',
                    ),
                    NavigationDestination(
                      icon: Icon(Icons.folder),
                      label: 'ملفات',
                    ),
                    NavigationDestination(
                      icon: Icon(Icons.memory),
                      label: 'النظام',
                    ),
                    NavigationDestination(
                      icon: Icon(Icons.terminal),
                      label: 'المحطة',
                    ),
                    NavigationDestination(
                      icon: Icon(Icons.menu),
                      label: 'المزيد',
                    ),
                  ],
                ),
              ),
      ),
    );
  }

  Widget _buildDashboard() {
    final isArabic = Localizations.localeOf(context).languageCode == 'ar';
    final installed = _termuxStatus['installed'] == true;
    final allowExternal = _termuxStatus['allowExternalApps'] == true;
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: isArabic ? CrossAxisAlignment.end : CrossAxisAlignment.start,
        children: [
          Text(
            isArabic ? 'لوحة القيادة الرئيسية' : 'Main Dashboard',
            style: Theme.of(context).textTheme.headlineSmall,
          ),
          const SizedBox(height: 16),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  Row(
                    children: [
                      Icon(installed ? Icons.check_circle : Icons.error, color: installed ? Colors.green : Colors.red),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(isArabic ? 'ترمكس مثبت' : 'Termux Installed'),
                      ),
                    ],
                  ),
                  const Divider(),
                  Row(
                    children: [
                      Icon(allowExternal ? Icons.check_circle : Icons.error, color: allowExternal ? Colors.green : Colors.red),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(isArabic ? 'تنفيذ الأوامر الخارجية مسموح' : 'External Apps Execution Allowed'),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          GridView.count(
            crossAxisCount: 2,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            children: [
              _quickActionCard(Icons.file_present, isArabic ? 'مدير الملفات' : 'File Manager', () {
                setState(() => _selectedIndex = 1);
              }),
              _quickActionCard(Icons.memory, isArabic ? 'مراقب النظام' : 'System Monitor', () {
                setState(() => _selectedIndex = 2);
              }),
              _quickActionCard(Icons.auto_awesome, isArabic ? 'الأتمتة' : 'Automation', () {
                setState(() => _selectedIndex = 3);
              }),
              _quickActionCard(Icons.assessment, isArabic ? 'التقارير' : 'Reports', () {
                setState(() => _selectedIndex = 4);
              }),
              _quickActionCard(Icons.workspace_premium, isArabic ? 'المشاريع' : 'Projects', () {
                setState(() => _selectedIndex = 5);
              }),
              _quickActionCard(Icons.settings, isArabic ? 'الإعدادات' : 'Settings', () {
                setState(() => _selectedIndex = 6);
              }),
            ],
          ),
          const SizedBox(height: 16),
          if (!installed || !allowExternal) ...[
            Card(
              color: Colors.orange.shade50,
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    Text(
                      isArabic ? 'إجراء مطلوب' : 'Action Required',
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      isArabic
                          ? 'يرجى منح ترمكس صلاحية تنفيذ الأوامر الخارجية وتخزين الملفات.'
                          : 'Please grant Termux external execution and storage permissions.',
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: ElevatedButton.icon(
                            onPressed: _requestTermuxPermission,
                            icon: const Icon(Icons.terminal),
                            label: Text(isArabic ? 'منح ترمكس' : 'Grant Termux'),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: ElevatedButton.icon(
                            onPressed: _requestStoragePermission,
                            icon: const Icon(Icons.storage),
                            label: Text(isArabic ? 'منح التخزين' : 'Grant Storage'),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _quickActionCard(IconData icon, String label, VoidCallback onTap) {
    return Card(
      child: InkWell(
        onTap: onTap,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 40),
            const SizedBox(height: 8),
            Text(label),
          ],
        ),
      ),
    );
  }

  Widget _buildDrawer() {
    final isArabic = Localizations.localeOf(context).languageCode == 'ar';
    return Drawer(
      child: ListView(
        padding: EdgeInsets.zero,
        children: [
          DrawerHeader(
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.primary,
            ),
            child: Text(
              isArabic ? 'القائمة' : 'Menu',
              style: TextStyle(
                color: Theme.of(context).colorScheme.onPrimary,
                fontSize: 24,
              ),
            ),
          ),
          ListTile(
            leading: const Icon(Icons.auto_awesome),
            title: Text(isArabic ? 'الأتمتة' : 'Automation'),
            onTap: () {
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text(isArabic ? 'الأتمتة - قيد التطوير' : 'Automation - Coming Soon')),
              );
            },
          ),
          ListTile(
            leading: const Icon(Icons.assessment),
            title: Text(isArabic ? 'التقارير' : 'Reports'),
            onTap: () {
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text(isArabic ? 'التقارير - قيد التطوير' : 'Reports - Coming Soon')),
              );
            },
          ),
          ListTile(
            leading: const Icon(Icons.workspace_premium),
            title: Text(isArabic ? 'المشاريع' : 'Projects'),
            onTap: () {
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text(isArabic ? 'المشاريع - قيد التطوير' : 'Projects - Coming Soon')),
              );
            },
          ),
          ListTile(
            leading: const Icon(Icons.code),
            title: const Text('OpenCode'),
            onTap: () {
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text(isArabic ? 'OpenCode - قيد التطوير' : 'OpenCode - Coming Soon')),
              );
            },
          ),
          ListTile(
            leading: const Icon(Icons.psychology),
            title: Text(isArabic ? 'AI Workspace' : 'AI Workspace'),
            onTap: () {
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text(isArabic ? 'AI Workspace - قيد التطوير' : 'AI Workspace - Coming Soon')),
              );
            },
          ),
          const Divider(),
          ListTile(
            leading: const Icon(Icons.settings),
            title: Text(isArabic ? 'الإعدادات' : 'Settings'),
            onTap: () {
              Navigator.pop(context);
              setState(() => _selectedIndex = 4);
            },
          ),
        ],
      ),
    );
  }
}

class FileManagerScreen extends StatefulWidget {
  const FileManagerScreen({super.key});

  @override
  State<FileManagerScreen> createState() => _FileManagerScreenState();
}

class _FileManagerScreenState extends State<FileManagerScreen> {
  static const platform = MethodChannel('karkhana.native.app/bridge');
  List<Map<String, dynamic>> _items = [];
  String _currentPath = '/mnt/sdcard/opencode/build-vault';
  bool _isLoading = false;

  Future<void> _loadDirectory(String path) async {
    setState(() => _isLoading = true);
    try {
      final result = await platform.invokeMethod('listVault', {'path': path});
      if (result['exists'] == true) {
        setState(() {
          _items = List<Map<String, dynamic>>.from(result['items']);
          _currentPath = path;
        });
      }
    } catch (e) {
      debugPrint('Load directory error: $e');
    } finally {
      setState(() => _isLoading = false);
    }
  }

  @override
  void initState() {
    super.initState();
    _loadDirectory('/mnt/sdcard/opencode/build-vault');
  }

  @override
  Widget build(BuildContext context) {
    final isArabic = Localizations.localeOf(context).languageCode == 'ar';
    return Scaffold(
      appBar: AppBar(
        title: Text(isArabic ? 'مدير الملفات' : 'File Manager'),
      ),
      body: Column(
        children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(8),
            color: Theme.of(context).colorScheme.surfaceContainerHighest,
            child: Text(
              _currentPath,
              style: Theme.of(context).textTheme.bodySmall,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          Expanded(
            child: _isLoading
                ? const Center(child: CircularProgressIndicator())
                : ListView.builder(
              itemCount: _items.length,
              itemBuilder: (context, index) {
                final item = _items[index];
                final isDir = item['isDirectory'] == true;
                return ListTile(
                  leading: Icon(isDir ? Icons.folder : Icons.description),
                  title: Text(item['name'] ?? ''),
                  trailing: isDir ? const Icon(Icons.chevron_right) : null,
                  onTap: isDir ? () => _loadDirectory(item['path']) : null,
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class SystemMonitorScreen extends StatefulWidget {
  const SystemMonitorScreen({super.key});

  @override
  State<SystemMonitorScreen> createState() => _SystemMonitorScreenState();
}

class _SystemMonitorScreenState extends State<SystemMonitorScreen> {
  static const platform = MethodChannel('karkhana.native.app/bridge');
  Map<String, dynamic> _guardStatus = {};
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _checkGuard();
  }

  Future<void> _checkGuard() async {
    try {
      final result = await platform.invokeMethod('checkFortressGuard');
      setState(() {
        _guardStatus = Map<String, dynamic>.from(result as Map);
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final isArabic = Localizations.localeOf(context).languageCode == 'ar';
    return Scaffold(
      appBar: AppBar(title: Text(isArabic ? 'مراقب النظام' : 'System Monitor')),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              children: [
                ListTile(
                  title: Text(isArabic ? 'مسار الخزنة' : 'Vault Path'),
                  subtitle: Text(_guardStatus['vaultPath'] ?? '-'),
                ),
                ListTile(
                  title: Text(isArabic ? 'فورتريس جارد موجود' : 'Fortress Guard Exists'),
                  subtitle: Text(_guardStatus['fortressGuardExists'] == true ? 'نعم' : 'لا'),
                ),
                ListTile(
                  title: Text(isArabic ? 'ترينيتي موجود' : 'Trinity Exists'),
                  subtitle: Text(_guardStatus['trinityExists'] == true ? 'نعم' : 'لا'),
                ),
                ListTile(
                  title: Text(isArabic ? 'حالة النظام موجود' : 'System State Exists'),
                  subtitle: Text(_guardStatus['stateExists'] == true ? 'نعم' : 'لا'),
                ),
                const Divider(),
                ListTile(
                  title: Text(isArabic ? 'تشغيل فورتريس جارد' : 'Run Fortress Guard'),
                  trailing: ElevatedButton(
                    onPressed: () async {
                      try {
                        await platform.invokeMethod('runFortressGuard', {'timeoutSec': 60});
                      } catch (e) {
                        debugPrint('Guard error: $e');
                      }
                    },
                    child: Text(isArabic ? 'تشغيل' : 'Run'),
                  ),
                ),
              ],
            ),
    );
  }
}

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final isArabic = Localizations.localeOf(context).languageCode == 'ar';
    return Scaffold(
      appBar: AppBar(title: Text(isArabic ? 'الإعدادات' : 'Settings')),
      body: ListView(
        children: [
          ListTile(
            title: Text(isArabic ? 'مسار الخزنة' : 'Vault Path'),
            subtitle: const Text('/mnt/sdcard/opencode/build-vault'),
          ),
          ListTile(
            title: Text(isArabic ? 'حالة ترمكس' : 'Termux Status'),
            subtitle: const Text('مراجعة الصلاحيات'),
          ),
          ListTile(
            title: Text(isArabic ? 'اللغة والاتجاه' : 'Language & Direction'),
            subtitle: Text(isArabic ? 'العربية - RTL' : 'English - LTR'),
          ),
          const Divider(),
          ListTile(
            title: Text(isArabic ? 'حول التطبيق' : 'About'),
            subtitle: const Text('KARKHANA Native v0.1.0'),
          ),
        ],
      ),
    );
  }
}