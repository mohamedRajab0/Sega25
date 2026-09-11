import 'package:flutter_test/flutter_test.dart';
import 'package:sega25_game/main.dart';

void main() {
  testWidgets('Sega25App builds without crashing', (WidgetTester tester) async {
    await tester.pumpWidget(const Sega25App());
    // StartScreen -> MainMenu is the initial route; just verify app boots
    expect(find.byType(Sega25App), findsOneWidget);
  });
}
