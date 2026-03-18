import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/locale_provider.dart';

class LanguageSwitcher extends StatelessWidget {
  const LanguageSwitcher({super.key});

  @override
  Widget build(BuildContext context) {
    final localeProvider = Provider.of<LocaleProvider>(context);
    final isArabic = localeProvider.locale.languageCode == 'ar';

    return PopupMenuButton<String>(
      icon: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.language, color: Color(0xFFFFC857)),
          const SizedBox(width: 4),
          Text(
            isArabic ? 'AR' : 'EN',
            style: const TextStyle(
              color: Color(0xFFFFC857),
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
      color: const Color(0xFF1A1A1E),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      itemBuilder: (context) => [
        PopupMenuItem(
          value: 'en',
          child: Row(
            children: [
              const Text(
                '🇬🇧',
                style: TextStyle(fontSize: 20),
              ),
              const SizedBox(width: 8),
              const Text('English', style: TextStyle(color: Colors.white)),
              if (!isArabic)
                const Padding(
                  padding: EdgeInsets.only(left: 8.0),
                  child: Icon(Icons.check, color: Color(0xFFFFC857), size: 16),
                ),
            ],
          ),
        ),
        PopupMenuItem(
          value: 'ar',
          child: Row(
            children: [
              const Text(
                '🇸🇦',
                style: TextStyle(fontSize: 20),
              ),
              const SizedBox(width: 8),
              const Text('العربية', style: TextStyle(color: Colors.white)),
              if (isArabic)
                const Padding(
                  padding: EdgeInsets.only(left: 8.0),
                  child: Icon(Icons.check, color: Color(0xFFFFC857), size: 16),
                ),
            ],
          ),
        ),
      ],
      onSelected: (String languageCode) {
        localeProvider.setLocale(Locale(languageCode));
      },
    );
  }
}
