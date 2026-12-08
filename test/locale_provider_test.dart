import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sega25_game/providers/locale_provider.dart';

void main() {
  testWidgets('first launch follows an English browser',
      (WidgetTester tester) async {
    SharedPreferences.setMockInitialValues({});
    tester.binding.platformDispatcher.localesTestValue = [
      const Locale('en', 'US'),
    ];
    addTearDown(tester.binding.platformDispatcher.clearLocalesTestValue);

    final provider = LocaleProvider();
    await tester.pump();

    expect(provider.locale.languageCode, 'en');
  });

  testWidgets('first launch follows an Arabic browser',
      (WidgetTester tester) async {
    SharedPreferences.setMockInitialValues({});
    tester.binding.platformDispatcher.localesTestValue = [
      const Locale('ar', 'EG'),
    ];
    addTearDown(tester.binding.platformDispatcher.clearLocalesTestValue);

    final provider = LocaleProvider();
    await tester.pump();

    expect(provider.locale.languageCode, 'ar');
  });

  testWidgets('an explicit choice wins over the browser language',
      (WidgetTester tester) async {
    SharedPreferences.setMockInitialValues({'language_code': 'ar'});
    tester.binding.platformDispatcher.localesTestValue = [
      const Locale('en', 'US'),
    ];
    addTearDown(tester.binding.platformDispatcher.clearLocalesTestValue);

    final provider = LocaleProvider();
    await tester.pump();

    expect(provider.locale.languageCode, 'ar');
  });
}
