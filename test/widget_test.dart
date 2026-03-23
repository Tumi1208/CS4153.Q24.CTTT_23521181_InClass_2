import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:lab_flappy_x/main.dart';

void main() {
  testWidgets('shows the personalized start screen', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const FlappyDucPhuApp());

    expect(find.text('Flappy Đức Phú'), findsNWidgets(2));
    expect(find.text('Play as Đức Phú'), findsOneWidget);
    expect(find.textContaining('Phu Huynh Le Duc'), findsOneWidget);
  });

  testWidgets('loads the configured profile image asset for the sprite', (
    WidgetTester tester,
  ) async {
    final ByteData imageBytes = await rootBundle.load(
      FlappyDucPhuApp.profileImagePath,
    );

    expect(imageBytes.lengthInBytes, greaterThan(0));

    await tester.pumpWidget(const FlappyDucPhuApp());
    await tester.pumpAndSettle();

    expect(find.byType(Image), findsWidgets);
    expect(find.text('ĐP'), findsNothing);
    expect(tester.takeException(), isNull);
  });
}
