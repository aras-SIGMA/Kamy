import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kamy_app/widgets/animated_icon.dart';
import 'package:lordicon/lordicon.dart';

void main() {
  testWidgets('animated icon memakai aset Lordicon dan ukuran tertentu', (
    tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: KamyAnimatedIcon(
            key: Key('animated-icon-home'),
            asset: 'assets/icons/home.json',
            size: 24,
            color: Color(0xFF2A63F5),
          ),
        ),
      ),
    );
    await tester.pump();

    expect(find.byKey(const Key('animated-icon-home')), findsOneWidget);

    final viewer = tester.widget<IconViewer>(
      find.descendant(
        of: find.byKey(const Key('animated-icon-home')),
        matching: find.byType(IconViewer),
      ),
    );
    expect(viewer.width, 24);
    expect(viewer.height, 24);
    expect(viewer.colorize, const Color(0xFF2A63F5));
  });
}
