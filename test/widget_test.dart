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
    
    // The 5th destination is the menu (more) icon
    expect(find.byIcon(Icons.menu), findsOneWidget);
  });

  testWidgets('drawer opens and shows menu items', (WidgetTester tester) async {
    await tester.pumpWidget(const KarkhanaApp());
    
    // Tap the menu icon in the NavigationBar (5th destination)
    await tester.tap(find.byIcon(Icons.menu).last);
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