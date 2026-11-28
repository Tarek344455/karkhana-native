import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:karkhana_native/main.dart';

void main() {
  testWidgets('home renders with navigation', (WidgetTester tester) async {
    await tester.pumpWidget(const KarkhanaApp());
    
    expect(find.byType(MaterialApp), findsOneWidget);
    expect(find.byType(Scaffold), findsOneWidget);
    expect(find.byType(NavigationBar), findsOneWidget);
    
    expect(find.byType(NavigationDestination), findsNWidgets(5));
    
    expect(find.byIcon(Icons.menu), findsOneWidget);
  });

  testWidgets('drawer opens and shows menu items', (WidgetTester tester) async {
    await tester.pumpWidget(const KarkhanaApp());
    
    await tester.tap(find.byIcon(Icons.menu));
    await tester.pumpAndSettle();
    
    // Drawer items are in Arabic (default locale)
    expect(find.text('الأتمتة'), findsOneWidget);
    expect(find.text('التقارير'), findsOneWidget);
    expect(find.text('المشاريع'), findsOneWidget);
    expect(find.text('OpenCode'), findsOneWidget);
    expect(find.text('AI Workspace'), findsOneWidget);
    expect(find.text('الإعدادات'), findsOneWidget);
  });
}