import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:provider/provider.dart';
import 'package:firebase_core/firebase_core.dart';
import 'firebase_options.dart';
import 'screens/start_screen.dart';
import 'providers/game_provider.dart';
import 'providers/account_provider.dart';
import 'providers/locale_provider.dart';
import 'services/online_service.dart';
import 'services/invite_service.dart';
import 'services/growth_analytics.dart';
import 'l10n/app_localizations.dart';
import 'theme/design_tokens.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // Initialize Firebase
  try {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
  } catch (e, st) {
    debugPrint('Firebase initialization error: $e');
    debugPrint('$st');
  }
  final inviteCode = InviteService.captureFromLaunchUrl();
  GrowthAnalytics.instance.log(
    'app_open',
    data: inviteCode == null ? null : {'invite': inviteCode},
  );
  if (inviteCode != null) {
    GrowthAnalytics.instance.log('invite_opened', data: {'code': inviteCode});
  }
  runApp(const Sega25App());
}

class Sega25App extends StatelessWidget {
  const Sega25App({super.key});

  @override
  Widget build(BuildContext context) {
    final ThemeData gameTheme = SegaTokens.theme();

    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => LocaleProvider()),
        ChangeNotifierProvider(create: (_) => GameProvider(OnlineService())),
        ChangeNotifierProvider(create: (_) => AccountProvider()),
      ],
      child: Consumer<LocaleProvider>(
        builder: (context, localeProvider, child) {
          return MaterialApp(
            title: 'Sega 25',
            debugShowCheckedModeBanner: false,
            theme: gameTheme,
            locale: localeProvider.locale,
            localizationsDelegates: const [
              AppLocalizations.delegate,
              GlobalMaterialLocalizations.delegate,
              GlobalWidgetsLocalizations.delegate,
              GlobalCupertinoLocalizations.delegate,
            ],
            supportedLocales: AppLocalizations.supportedLocales,
            home: const StartScreen(),
          );
        },
      ),
    );
  }
}
