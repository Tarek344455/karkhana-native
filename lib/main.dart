import 'package:flutter/material.dart';

void main() {
  runApp(const KarkhanaApp());
}

class KarkhanaApp extends StatelessWidget {
  const KarkhanaApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'KARKHANA Native',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.indigo),
        useMaterial3: true,
      ),
      home: const HomeScreen(),
    );
  }
}

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('KARKHANA Native')),
      body: const Center(
        child: Text('KARKHANA Native — Phase 1 skeleton'),
      ),
    );
  }
}