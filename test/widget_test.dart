// This is a basic Flutter widget test.
//
// To perform an interaction with a widget in your test, use the WidgetTester
// utility in the flutter_test package. For example, you can send tap and scroll
// gestures. You can also use WidgetTester to find child widgets in the widget
// tree, read text, and verify that the values of widget properties are correct.


import 'package:flutter_test/flutter_test.dart';

import 'package:kasirkita/main.dart';

void main() {
  testWidgets('Main menu loads correctly', (WidgetTester tester) async {
    // Build our app and trigger a frame.
    await tester.pumpWidget(const MyApp());

    // Verify that the main menu is displayed
    expect(find.text('Sistem Kasir'), findsOneWidget);
    expect(find.text('Masuk ke Mesin Kasir'), findsOneWidget);
    expect(find.text('Lihat Katalog (QR Source)'), findsOneWidget);
  });
}
