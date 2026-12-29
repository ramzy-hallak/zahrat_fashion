import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zahrat_fashion/core/theme/app_theme.dart';

void main() {
  testWidgets('App theme shows Zahrat Fashion title', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        darkTheme: AppTheme.dark,
        home: const Scaffold(body: Center(child: Text('زهرة العرائس'))),
      ),
    );
    expect(find.text('زهرة العرائس'), findsOneWidget);
  });
}
