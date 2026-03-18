import 'package:flutter/material.dart';
import '../l10n/app_localizations.dart';

class InstructionsScreen extends StatelessWidget {
  const InstructionsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(
          title: Text(l10n.gameInstructions),
          backgroundColor: const Color(0xFF1A1A1E),
          foregroundColor: const Color(0xFFFFC857)),
      body: Container(
        decoration: const BoxDecoration(
            gradient:
                LinearGradient(colors: [Color(0xFF0A0A0E), Color(0xFF1A1A2E)])),
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _card(
                l10n.objective,
                [
                  l10n.objectiveText,
                ],
                Icons.flag,
                const Color(0xFF4ECDC4),
              ),
              _card(
                l10n.howToPlay,
                [
                  l10n.rule1,
                  l10n.rule2,
                  l10n.rule3,
                  l10n.rule4,
                  l10n.rule5,
                  l10n.rule6,
                ],
                Icons.gamepad,
                const Color(0xFFFF6B6B),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _card(String title, List<String> points, IconData icon, Color color) {
    return Card(
      color: const Color(0xFF1A1A1E),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      margin: const EdgeInsets.only(bottom: 16),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                    color: color.withAlpha((0.2 * 255).round()),
                    borderRadius: BorderRadius.circular(10)),
                child: Icon(icon, color: color)),
            const SizedBox(width: 12),
            Text(title,
                style: TextStyle(
                    color: color, fontWeight: FontWeight.bold, fontSize: 18)),
          ]),
          const SizedBox(height: 10),
          for (final p in points)
            Padding(
              padding: const EdgeInsets.only(bottom: 6),
              child:
                  Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Container(
                    margin: const EdgeInsets.only(top: 6),
                    width: 6,
                    height: 6,
                    decoration:
                        BoxDecoration(color: color, shape: BoxShape.circle)),
                const SizedBox(width: 8),
                Expanded(
                    child: Text(p,
                        style:
                            const TextStyle(color: Colors.white, height: 1.5))),
              ]),
            ),
        ]),
      ),
    );
  }
}
