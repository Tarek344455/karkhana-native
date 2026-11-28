import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:karkhana_native/main.dart';

void main() {
  testWidgets('home renders', (WidgetTester tester) async {
    await tester.pumpWidget(const KarkhanaApp());
    expect(find.byType(MaterialApp), findsOneWidget);
    expect(find.byType(Scaffold), findsOneWidget);
    expect(find.byType(AppBar), findsOneWidget);
  });
}