import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:firebase_core/firebase_core.dart';
import 'firebase_options.dart';
import 'screens/main_menu.dart';
import 'screens/start_screen.dart';
import 'providers/game_provider.dart';
import 'providers/account_provider.dart';
import 'providers/locale_provider.dart';
import 'services/online_service.dart';
import 'l10n/app_localizations.dart';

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
  runApp(const Sega25App());
}

class Sega25App extends StatelessWidget {
  const Sega25App({super.key});

  @override
  Widget build(BuildContext context) {
    const colorPrimary = Color(0xFFFFC857);
    final ThemeData gameTheme = ThemeData(
      brightness: Brightness.dark,
      scaffoldBackgroundColor: const Color(0xFF0F1724),
      primaryColor: colorPrimary,
      colorScheme: ColorScheme.fromSeed(
        seedColor: colorPrimary,
        primary: colorPrimary,
        secondary: const Color(0xFF2DD4BF),
        background: const Color(0xFF0F1724),
        surface: const Color(0xFF111827),
        onPrimary: Colors.black,
        onSecondary: Colors.white,
        brightness: Brightness.dark,
      ),
      textTheme: GoogleFonts.interTextTheme().apply(
        bodyColor: const Color(0xFFE6E7EA),
        displayColor: const Color(0xFFE6E7EA),
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: Color(0xFF0B1220),
        centerTitle: true,
        elevation: 2,
      ),
      cardColor: const Color(0xFF0E1620),
    );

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
