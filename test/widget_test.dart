import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('Flutter test environment renders a Material app', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: Center(child: Text('SokoChai')),
        ),
      ),
    );

    expect(find.text('SokoChai'), findsOneWidget);
  });
}
