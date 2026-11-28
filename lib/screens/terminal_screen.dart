import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class TerminalScreen extends StatefulWidget {
  const TerminalScreen({super.key});

  @override
  State<TerminalScreen> createState() => _TerminalScreenState();
}

class _TerminalScreenState extends State<TerminalScreen> {
  static const platform = MethodChannel('karkhana.native.app/bridge');
  final TextEditingController _controller = TextEditingController();
  final List<String> _history = [];
  final List<String> _output = [];
  bool _isLoading = false;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _runCommand(String command) async {
    setState(() {
      _history.add(command);
      _output.add('\$ $command');
      _isLoading = true;
    });
    _controller.clear();

    try {
      final result = await platform.invokeMethod('runTermuxCommand', {
        'command': command.split(' ').first,
        'args': command.split(' ').skip(1).toList(),
        'timeoutSec': 30,
      });
      setState(() {
        _output.add(result['output'] ?? result['error'] ?? 'No output');
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _output.add('Error: $e');
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final isArabic = Localizations.localeOf(context).languageCode == 'ar';
    return Scaffold(
      appBar: AppBar(
        title: Text(isArabic ? 'المحطة الطرفية' : 'Terminal'),
        actions: [
          IconButton(
            icon: const Icon(Icons.clear_all),
            onPressed: () => setState(() {
              _history.clear();
              _output.clear();
            }),
          ),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: _output.length,
              itemBuilder: (context, index) {
                return SelectableText(
                  _output[index],
                  style: const TextStyle(fontFamily: 'monospace', fontSize: 13),
                );
              },
            ),
          ),
          if (_isLoading) const LinearProgressIndicator(),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                Text('\$ ', style: const TextStyle(fontFamily: 'monospace', fontSize: 16)),
                Expanded(
                  child: TextField(
                    controller: _controller,
                    decoration: const InputDecoration(
                      hintText: 'Enter command...',
                      border: OutlineInputBorder(),
                      contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                    ),
                    style: const TextStyle(fontFamily: 'monospace', fontSize: 14),
                    onSubmitted: (value) {
                      if (value.trim().isNotEmpty) {
                        _runCommand(value.trim());
                      }
                    },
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