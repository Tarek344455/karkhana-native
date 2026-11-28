import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:karkhana_native/main.dart';

void main() {
  testWidgets('home renders with navigation', (WidgetTester tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        locale: Locale('ar'),
        home: KarkhanaApp(),
      ),
    );
    
    expect(find.byType(MaterialApp), findsOneWidget);
    expect(find.byType(Scaffold), findsOneWidget);
    expect(find.byType(NavigationBar), findsOneWidget);
    
    expect(find.byType(NavigationDestination), findsNWidgets(5));
  });
}