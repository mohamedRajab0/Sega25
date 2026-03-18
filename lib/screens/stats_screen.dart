import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/account_provider.dart';
import '../utils/avatar_provider.dart';
import '../l10n/app_localizations.dart';

class StatsScreen extends StatelessWidget {
  const StatsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final acc = context.watch<AccountProvider>().account;
    final stats = acc?.stats ?? {};
    final rating = (stats['rating'] ?? 1200) as int;
    final best = (stats['bestRating'] ?? rating) as int;
    final games = (stats['games'] ?? 0) as int;
    final wins = (stats['wins'] ?? 0) as int;
    final losses = (stats['losses'] ?? 0) as int;
    final draws = (stats['draws'] ?? 0) as int;

    return Scaffold(
      appBar: AppBar(title: Text(l10n.yourStatistics)),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            CircleAvatar(
              radius: 28,
              backgroundImage: avatarProvider(acc?.profilePath),
              child: acc?.profilePath == null ? const Icon(Icons.person) : null,
            ),
            const SizedBox(width: 12),
            Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(acc?.name ?? l10n.profile,
                  style: const TextStyle(
                      fontSize: 18, fontWeight: FontWeight.bold)),
              Text('${l10n.rating}: $rating (${l10n.bestRating}: $best)',
                  style: const TextStyle(color: Colors.white70)),
            ])
          ]),
          const SizedBox(height: 16),
          _card(l10n.yourStatistics, [
            _row(l10n.games, games),
            _row(l10n.wins, wins),
            _row(l10n.losses, losses),
            _row(l10n.draws, draws),
          ]),
          const SizedBox(height: 12),
          _card(l10n.gamesByDifficulty, [
            _row('${l10n.easy} (${l10n.wins})', stats['ai_easy_wins'] ?? 0),
            _row('${l10n.easy} (${l10n.losses})', stats['ai_easy_losses'] ?? 0),
            _row('${l10n.medium} (${l10n.wins})', stats['ai_medium_wins'] ?? 0),
            _row('${l10n.medium} (${l10n.losses})',
                stats['ai_medium_losses'] ?? 0),
            _row('${l10n.hard} (${l10n.wins})', stats['ai_hard_wins'] ?? 0),
            _row('${l10n.hard} (${l10n.losses})', stats['ai_hard_losses'] ?? 0),
            _row('${l10n.expert} (${l10n.wins})', stats['ai_expert_wins'] ?? 0),
            _row('${l10n.expert} (${l10n.losses})',
                stats['ai_expert_losses'] ?? 0),
          ]),
        ]),
      ),
    );
  }

  Widget _card(String title, List<Widget> children) => Container(
        width: double.infinity,
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: const Color(0xFF1A1A1E),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
              color: const Color(0xFFFFC857).withAlpha((0.3 * 255).round())),
        ),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(title,
              style: const TextStyle(
                  color: Color(0xFFFFC857), fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          ...children,
        ]),
      );

  Widget _row(String label, Object value) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 4),
        child:
            Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
          Text(label, style: const TextStyle(color: Colors.white70)),
          Text('$value', style: const TextStyle(color: Colors.white)),
        ]),
      );
}
