import 'package:flutter_test/flutter_test.dart';
import 'package:sega25_game/services/campaign_attribution.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('restores the saved first-touch campaign', () async {
    SharedPreferences.setMockInitialValues({
      'growth_acquisition_v1':
          '{"source":"tiktok","medium":"video","campaign":"launch"}',
    });

    final values = await CampaignAttribution.init();

    expect(values['source'], 'tiktok');
    expect(values['medium'], 'video');
    expect(values['campaign'], 'launch');
  });
}
