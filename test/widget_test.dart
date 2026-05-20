// This is a basic Flutter widget test for TuEspacio.
//
// To perform an interaction with a widget in your test, use the WidgetTester
// utility in the flutter_test package. For example, you can send tap and scroll
// gestures. You can also use WidgetTester to find child widgets in the widget
// tree, read text, and verify that the values of widget properties are correct.

import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:tuespacio/core/database/local_storage.dart';
import 'package:tuespacio/main.dart';

void main() {
  testWidgets('TuEspacio initial load test', (WidgetTester tester) async {
    // Setup Mock SharedPreferences before initializing LocalStorage
    SharedPreferences.setMockInitialValues({});
    await LocalStorage.init();

    // Build our app and trigger a frame.
    await tester.pumpWidget(const TuEspacioApp());
    await tester.pumpAndSettle();

    // Verify that welcome texts and emotional checks are found.
    expect(find.text('TuEspacio'), findsWidgets);
    expect(find.text('Frase del día'), findsOneWidget);
  });
}
