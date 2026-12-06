import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/locale_provider.dart';
import '../theme/design_tokens.dart';

class LanguageSwitcher extends StatelessWidget {
  const LanguageSwitcher({super.key});

  @override
  Widget build(BuildContext context) {
    final localeProvider = Provider.of<LocaleProvider>(context);
    final isArabic = localeProvider.locale.languageCode == 'ar';

    return PopupMenuButton<String>(
      tooltip: isArabic ? 'اللغة' : 'Language',
      icon: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.language, color: SegaTokens.gold, size: 21),
          const SizedBox(width: 4),
          Text(
            isArabic ? 'AR' : 'EN',
            style: const TextStyle(
              color: SegaTokens.goldLight,
              fontWeight: FontWeight.w700,
              fontSize: 12,
            ),
          ),
        ],
      ),
      color: SegaTokens.surfaceAlt,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(SegaTokens.r12),
        side: BorderSide(color: SegaTokens.gold.withAlpha(70)),
      ),
      itemBuilder: (context) => [
        _item('en', '🇬🇧', 'English', !isArabic),
        _item('ar', '🇪🇬', 'العربية', isArabic),
      ],
      onSelected: (String languageCode) {
        localeProvider.setLocale(Locale(languageCode));
      },
    );
  }

  PopupMenuItem<String> _item(
      String value, String flag, String label, bool selected) {
    return PopupMenuItem<String>(
      value: value,
      child: Row(
        children: [
          Text(flag, style: const TextStyle(fontSize: 19)),
          const SizedBox(width: 8),
          Text(
            label,
            style: const TextStyle(
              color: SegaTokens.textPrimary,
              fontSize: 13.5,
            ),
          ),
          if (selected)
            const Padding(
              padding: EdgeInsets.only(left: 8.0),
              child: Icon(Icons.check, color: SegaTokens.gold, size: 16),
            ),
        ],
      ),
    );
  }
}
