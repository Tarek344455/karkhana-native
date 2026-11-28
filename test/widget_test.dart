import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:karkhana_native/main.dart';

void main() {
  testWidgets('home renders without crashing', (WidgetTester tester) async {
    await tester.pumpWidget(const KarkhanaApp());
    
    // Basic structure checks - no pumpAndSettle to avoid timeout
    expect(find.byType(MaterialApp), findsOneWidget);
    expect(find.byType(Scaffold), findsOneWidget);
    expect(find.byType(Directionality), findsOneWidget);
    
    // Check that the app renders without crashing
    expect(find.text('KARKHANA Native'), findsOneWidget);
  });
}