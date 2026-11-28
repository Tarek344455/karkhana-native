import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class AIWorkspaceScreen extends StatefulWidget {
  const AIWorkspaceScreen({super.key});

  @override
  State<AIWorkspaceScreen> createState() => _AIWorkspaceScreenState();
}

class _AIWorkspaceScreenState extends State<AIWorkspaceScreen> {
  static const platform = MethodChannel('karkhana.native.app/bridge');
  final TextEditingController _promptController = TextEditingController();
  final List<Map<String, String>> _messages = [];
  bool _isLoading = false;
  String _selectedRole = 'Plan';
  String _selectedModel = 'nemotron';

  final List<String> _roles = ['Plan', 'Builder', 'Reviewer', 'Guard'];
  final List<String> _models = ['nemotron', 'deepseek', 'qwen', 'claude-cli'];

  @override
  void dispose() {
    _promptController.dispose();
    super.dispose();
  }

  Future<void> _sendPrompt() async {
    final prompt = _promptController.text.trim();
    if (prompt.isEmpty) return;

    setState(() {
      _messages.add({'role': 'user', 'content': prompt});
      _isLoading = true;
    });
    _promptController.clear();

    try {
      final result = await platform.invokeMethod('runKashkoolSavior', {
        'role': _selectedRole,
        'model': _selectedModel,
        'prompt': prompt,
        'timeoutSec': 120,
      });
      setState(() {
        _messages.add({'role': 'assistant', 'content': result['output'] ?? result['error'] ?? 'No response'});
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _messages.add({'role': 'assistant', 'content': 'Error: $e'});
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final isArabic = Localizations.localeOf(context).languageCode == 'ar';
    return Scaffold(
      appBar: AppBar(
        title: Text(isArabic ? 'مساحة العمل الذكية' : 'AI Workspace'),
        actions: [
          PopupMenuButton<String>(
            onSelected: (value) => setState(() => _selectedRole = value),
            itemBuilder: (context) => _roles.map((r) => PopupMenuItem(value: r, child: Text(r))).toList(),
            child: Padding(
              padding: const EdgeInsets.all(8),
              child: Text('Role: $_selectedRole'),
            ),
          ),
          PopupMenuButton<String>(
            onSelected: (value) => setState(() => _selectedModel = value),
            itemBuilder: (context) => _models.map((m) => PopupMenuItem(value: m, child: Text(m))).toList(),
            child: Padding(
              padding: const EdgeInsets.all(8),
              child: Text('Model: $_selectedModel'),
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: _messages.length,
              itemBuilder: (context, index) {
                final msg = _messages[index];
                final isUser = msg['role'] == 'user';
                return Align(
                  alignment: isUser ? Alignment.centerRight : Alignment.centerLeft,
                  child: Container(
                    margin: const EdgeInsets.symmetric(vertical: 4),
                    padding: const EdgeInsets.all(12),
                    constraints: BoxConstraints(maxWidth: MediaQuery.of(context).size.width * 0.8),
                    decoration: BoxDecoration(
                      color: isUser ? Theme.of(context).colorScheme.primary : Theme.of(context).colorScheme.surfaceContainerHighest,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: SelectableText(
                      msg['content'] ?? '',
                      style: TextStyle(
                        color: isUser ? Theme.of(context).colorScheme.onPrimary : Theme.of(context).colorScheme.onSurface,
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
          if (_isLoading) const LinearProgressIndicator(),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _promptController,
                    decoration: const InputDecoration(
                      hintText: 'Enter prompt...',
                      border: OutlineInputBorder(),
                      contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                    ),
                    maxLines: 3,
                    onSubmitted: (_) => _sendPrompt(),
                  ),
                ),
                const SizedBox(width: 8),
                IconButton(
                  icon: const Icon(Icons.send),
                  onPressed: _isLoading ? null : _sendPrompt,
                  style: IconButton.styleFrom(
                    backgroundColor: Theme.of(context).colorScheme.primary,
                    foregroundColor: Theme.of(context).colorScheme.onPrimary,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}