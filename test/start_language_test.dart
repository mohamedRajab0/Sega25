import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sega25_game/main.dart';
import 'package:sega25_game/widgets/language_switcher.dart';

void main() {
  testWidgets('start screen language switcher is tappable',
      (WidgetTester tester) async {
    SharedPreferences.setMockInitialValues({'language_code': 'ar'});

    await tester.pumpWidget(const Sega25App());
    await tester.pump(const Duration(milliseconds: 500));
    await tester.pump(const Duration(milliseconds: 500));
    await tester.pump(const Duration(milliseconds: 500));

    // ignore: avoid_print
    print(tester.widgetList<Text>(find.byType(Text)).map((t) => t.data).toList());
    expect(find.textContaining('أهلاً'), findsOneWidget);

    await tester.tap(find.byType(LanguageSwitcher));
    for (var i = 0; i < 10; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
    await tester.tap(find.text('English'));
    for (var i = 0; i < 10; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }

    // ignore: avoid_print
    print(tester.widgetList<Text>(find.byType(Text)).map((t) => t.data).toList());
    expect(find.textContaining('Welcome'), findsOneWidget);
  });
}
