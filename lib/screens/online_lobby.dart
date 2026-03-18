import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/game_provider.dart';
import '../models/enums.dart';
import 'game_screen.dart';
import '../l10n/app_localizations.dart';

class OnlineLobbyScreen extends StatefulWidget {
  const OnlineLobbyScreen({super.key});

  @override
  State<OnlineLobbyScreen> createState() => _OnlineLobbyScreenState();
}

class _OnlineLobbyScreenState extends State<OnlineLobbyScreen> {
  final codeCtrl = TextEditingController();
  String? createdId;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final gp = context.watch<GameProvider>();
    return Scaffold(
      appBar: AppBar(
          title: Text(l10n.playOnline),
          backgroundColor: const Color(0xFF1A1A1E),
          foregroundColor: const Color(0xFFFFC857)),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            ElevatedButton.icon(
              onPressed: () async {
                final id = await gp.createOnlineRoom();
                setState(() => createdId = id);
              },
              icon: const Icon(Icons.add),
              label: Text(l10n.createGame),
            ),
            if (createdId != null) ...[
              const SizedBox(height: 10),
              SelectableText('${l10n.gameId}: $createdId',
                  style: const TextStyle(color: Color(0xFFFFC857))),
              const SizedBox(height: 8),
              ElevatedButton(
                onPressed: () {
                  Navigator.push(
                      context,
                      MaterialPageRoute(
                          builder: (_) =>
                              const GameScreen(mode: GameMode.online)));
                },
                child: Text(l10n.createGame),
              )
            ],
            const Divider(height: 32),
            TextField(
              controller: codeCtrl,
              decoration: InputDecoration(
                labelText: l10n.enterGameId,
                labelStyle: const TextStyle(color: Colors.white70),
                enabledBorder: const OutlineInputBorder(
                    borderSide: BorderSide(color: Colors.white24)),
                focusedBorder: const OutlineInputBorder(
                    borderSide: BorderSide(color: Color(0xFFFFC857))),
              ),
            ),
            const SizedBox(height: 8),
            ElevatedButton(
              onPressed: () async {
                await gp.joinOnlineRoom(codeCtrl.text.trim());
                if (mounted) {
                  Navigator.push(
                      context,
                      MaterialPageRoute(
                          builder: (_) =>
                              const GameScreen(mode: GameMode.online)));
                }
              },
              child: Text(l10n.join),
            ),
            const Spacer(),
            Text(l10n.waitingForPlayer,
                style: const TextStyle(color: Colors.white60)),
          ],
        ),
      ),
    );
  }
}
