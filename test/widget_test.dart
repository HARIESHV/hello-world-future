import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hello_world_3d/main.dart';

void main() {
  testWidgets('Single screen renders title, subtitle, one button and popup',
      (WidgetTester tester) async {
    await tester.pumpWidget(const HelloWorldApp());
    // Wait for the entrance controller to finish before interacting.
    await tester.pump(const Duration(milliseconds: 2400));

    expect(find.bySemanticsLabel('HELLO WORLD!'), findsOneWidget);
    expect(find.text('Welcome to the World of Innovation.'), findsOneWidget);
    expect(find.byType(FilledButton), findsOneWidget);
    expect(find.text('SAY HELLO'), findsOneWidget);
    expect(find.text('Hello! Have a Wonderful Day!'), findsNothing);

    await tester.tap(find.byType(FilledButton));
    await tester.pump(const Duration(milliseconds: 700));

    expect(find.text('Hello! Have a Wonderful Day!'), findsOneWidget);
  });

  testWidgets('Bundled Lottie animation asset is valid', (WidgetTester tester) async {
    final data = await tester.runAsync(
      () => rootBundle.load('assets/lottie/hello_glow.json'),
    );
    expect(data, isNotNull);
    expect(data!.lengthInBytes, greaterThan(100));
  });
}
