import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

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
            : IndexedStack(
                index: _selectedIndex,
                children: [
                  _buildDashboard(),
                  _buildFileManager(),
                  _buildSystemMonitor(),
                  _buildSettings(),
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
              icon: Icon(Icons.settings),
              label: 'الإعدادات',
            ),
          ],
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
              _quickActionCard(Icons.file_present, isArabic ? 'مدير الملفات' : 'File Manager', () {}),
              _quickActionCard(Icons.memory, isArabic ? 'مراقب النظام' : 'System Monitor', () {}),
              _quickActionCard(Icons.code, isArabic ? 'جلسات OpenCode' : 'OpenCode Sessions', () {}),
              _quickActionCard(Icons.auto_awesome, isArabic ? 'الأتمتة والوظائف' : 'Automation', () {}),
              _quickActionCard(Icons.notifications, isArabic ? 'التقارير والإشعارات' : 'Reports', () {}),
              _quickActionCard(Icons.settings, isArabic ? 'الإعدادات' : 'Settings', () {}),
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

  Widget _buildFileManager() {
    return const Center(child: Text('مدير الملفات - قيد التطوير'));
  }

  Widget _buildSystemMonitor() {
    return const Center(child: Text('مراقب النظام - قيد التطوير'));
  }

  Widget _buildSettings() {
    return const SettingsScreen();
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
        ],
      ),
    );
  }
}