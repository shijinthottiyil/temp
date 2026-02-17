import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:user_management_app/main.dart';

void main() {
  testWidgets('App renders without crashing', (WidgetTester tester) async {
    await tester.pumpWidget(const ProviderScope(child: UserManagementApp()));
    // App renders and shows MaterialApp via GoRouter
    expect(find.byType(MaterialApp), findsOneWidget);

    // Allow pending timers (from Dio/network calls) to settle
    await tester.pumpAndSettle(const Duration(seconds: 5));
  });
}
