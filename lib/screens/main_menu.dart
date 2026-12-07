import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../l10n/app_localizations.dart';
import '../models/enums.dart';
import '../providers/account_provider.dart';
import '../services/growth_analytics.dart';
import '../services/invite_service.dart';
import '../theme/design_tokens.dart';
import '../theme/saidi_art.dart';
import '../utils/avatar_provider.dart';
import '../widgets/language_switcher.dart';
import 'account_screen.dart';
import 'game_screen.dart';
import 'instructions.dart';
import 'login_screen.dart';
import 'online_lobby.dart';
import 'profile_screen.dart';
import 'stats_screen.dart';

class MainMenuScreen extends StatefulWidget {
  const MainMenuScreen({super.key});

  @override
  State<MainMenuScreen> createState() => _MainMenuScreenState();
}

class _MainMenuScreenState extends State<MainMenuScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _introController;
  late final Animation<double> _intro;

  @override
  void initState() {
    super.initState();
    _introController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 700),
    );
    _intro = CurvedAnimation(parent: _introController, curve: Curves.easeOutCubic);
    _introController.forward();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final code = InviteService.takePendingRoom();
      if (code == null) return;
      GrowthAnalytics.instance.log('invite_join_started', data: {'code': code});
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => OnlineLobbyScreen(
            initialCode: code,
            autoJoin: true,
          ),
        ),
      );
    });
  }

  @override
  void dispose() {
    _introController.dispose();
    super.dispose();
  }

  void _startGame(GameMode mode, {Difficulty? difficulty}) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => GameScreen(mode: mode, difficulty: difficulty),
      ),
    );
  }

  void _openOnline() {
    final account = context.read<AccountProvider>();
    if (account.isOfflineMode) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(AppLocalizations.of(context).offlineOnlineHint),
        ),
      );
      return;
    }
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const OnlineLobbyScreen()),
    );
  }

  /// Starts quick match with one tap, creating a guest profile if needed.
  Future<void> _playNow() async {
    final l10n = AppLocalizations.of(context);
    final account = context.read<AccountProvider>();
    GrowthAnalytics.instance.log('play_now_tapped', data: {'source': 'menu'});

    if (account.account == null &&
        account.cloudUser == null &&
        account.userId == null) {
      await account.createGuestAccount(name: l10n.guest);
    }
    if (!mounted) return;

    if (account.isOfflineMode) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.offlineOnlineHint)),
      );
      return;
    }

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => const OnlineLobbyScreen(autoQuickMatch: true),
      ),
    );
  }

  Future<void> _shareApp() async {
    final l10n = AppLocalizations.of(context);
    GrowthAnalytics.instance.log('share_app_tapped', data: {'source': 'menu'});
    final text = l10n.shareAppMessage(
      InviteService.appLink(ref: GrowthAnalytics.instance.installId),
    );
    final opened = await InviteService.shareOnWhatsApp(text);
    if (opened) return;
    await Clipboard.setData(ClipboardData(text: text));
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(l10n.linkCopied)),
    );
  }

  void _showDifficultyDialog() {
    final l10n = AppLocalizations.of(context);
    showDialog<void>(
      context: context,
      builder: (dialogContext) => Dialog(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(18, 22, 18, 14),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.psychology_alt_outlined,
                      color: SegaTokens.gold, size: 22),
                  const SizedBox(width: 8),
                  Text(
                    l10n.selectDifficulty,
                    style: const TextStyle(
                      fontFamily: 'Cairo',
                      fontSize: 19,
                      fontWeight: FontWeight.w800,
                      color: SegaTokens.goldLight,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              const SaidiDivider(width: 150),
              const SizedBox(height: 6),
              _difficultyTile(dialogContext, l10n.easy, Difficulty.easy, 1),
              _difficultyTile(dialogContext, l10n.medium, Difficulty.medium, 2),
              _difficultyTile(dialogContext, l10n.hard, Difficulty.hard, 3),
              _difficultyTile(dialogContext, l10n.expert, Difficulty.expert, 4),
              const SizedBox(height: 4),
              TextButton(
                onPressed: () => Navigator.of(dialogContext).pop(),
                child: Text(l10n.close),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _difficultyTile(
      BuildContext dialogContext, String label, Difficulty d, int level) {
    final accent = switch (d) {
      Difficulty.easy => SegaTokens.nileLight,
      Difficulty.medium => SegaTokens.gold,
      Difficulty.hard => SegaTokens.terracottaLight,
      Difficulty.expert => SegaTokens.crimsonLight,
    };
    return InkWell(
      borderRadius: BorderRadius.circular(SegaTokens.r12),
      onTap: () {
        Navigator.of(dialogContext).pop();
        _startGame(GameMode.singlePlayer, difficulty: d);
      },
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 9),
        child: Row(
          children: [
            Container(
              width: 34,
              height: 34,
              decoration: BoxDecoration(
                color: accent.withAlpha(26),
                shape: BoxShape.circle,
                border: Border.all(color: accent.withAlpha(90)),
              ),
              child: Icon(Icons.smart_toy_outlined, color: accent, size: 18),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                label,
                style: const TextStyle(
                  color: SegaTokens.textPrimary,
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            for (int i = 0; i < 4; i++)
              Container(
                width: 6,
                height: 14,
                margin: const EdgeInsets.only(left: 3),
                decoration: BoxDecoration(
                  color: i < level ? accent : Colors.white.withAlpha(24),
                  borderRadius: BorderRadius.circular(3),
                ),
              ),
            const SizedBox(width: 6),
            const Icon(Icons.chevron_left,
                color: SegaTokens.textMuted, size: 18),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final account = context.watch<AccountProvider>();

    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        title: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SegaEmblem(size: 28, glow: false),
            const SizedBox(width: 8),
            Text(l10n.appName),
          ],
        ),
        actions: [
          const LanguageSwitcher(),
          const SizedBox(width: 2),
          _accountButton(context, account, l10n),
          const SizedBox(width: 6),
        ],
      ),
      body: SaidiBackdrop(
        child: SafeArea(
          child: Column(
            children: [
              if (account.isOfflineMode) _offlineBanner(l10n),
              Expanded(
                child: AnimatedBuilder(
                  animation: _intro,
                  builder: (context, child) => Opacity(
                    opacity: _intro.value.clamp(0.0, 1.0),
                    child: Transform.translate(
                      offset: Offset(0, 22 * (1 - _intro.value)),
                      child: child,
                    ),
                  ),
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.fromLTRB(22, 54, 22, 24),
                    child: Column(
                      children: [
                        const SegaLogo(emblemSize: 138),
                        const SizedBox(height: 14),
                        if (account.account != null)
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 14, vertical: 7),
                            decoration: BoxDecoration(
                              color: SegaTokens.nile.withAlpha(38),
                              borderRadius:
                                  BorderRadius.circular(SegaTokens.r24),
                              border: Border.all(
                                  color: SegaTokens.nileLight.withAlpha(70)),
                            ),
                            child: Text(
                              '${l10n.welcome} ${account.account!.name}',
                              style: const TextStyle(
                                color: SegaTokens.nileLight,
                                fontSize: 12.5,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        const SizedBox(height: 22),
                        _menuCard(
                          title: l10n.playNow,
                          subtitle: l10n.playNowHint,
                          icon: Icons.bolt,
                          accent: SegaTokens.gold,
                          onTap: _playNow,
                          featured: true,
                        ),
                        const SizedBox(height: 12),
                        _menuCard(
                          title: l10n.playVsAi,
                          subtitle: l10n.selectDifficulty,
                          icon: Icons.smart_toy_outlined,
                          accent: SegaTokens.gold,
                          onTap: _showDifficultyDialog,
                        ),
                        const SizedBox(height: 12),
                        _menuCard(
                          title: l10n.playLocal,
                          subtitle: l10n.playLocalHint,
                          icon: Icons.people_alt_outlined,
                          accent: SegaTokens.terracottaLight,
                          onTap: () => _startGame(GameMode.twoPlayer),
                        ),
                        const SizedBox(height: 12),
                        _menuCard(
                          title: l10n.playOnline,
                          subtitle: account.isOfflineMode
                              ? l10n.offlineOnlineHint
                              : l10n.onlineHint,
                          icon: Icons.public,
                          accent: SegaTokens.nileLight,
                          onTap: _openOnline,
                        ),
                        const SizedBox(height: 20),
                        const SaidiDivider(width: 170),
                        const SizedBox(height: 14),
                        Wrap(
                          alignment: WrapAlignment.center,
                          spacing: 8,
                          runSpacing: 8,
                          children: [
                            _smallAction(
                              l10n.account,
                              Icons.person_outline,
                              () => Navigator.push(
                                context,
                                MaterialPageRoute(
                                    builder: (_) => const AccountScreen()),
                              ),
                            ),
                            _smallAction(
                              l10n.statistics,
                              Icons.insights_outlined,
                              () => Navigator.push(
                                context,
                                MaterialPageRoute(
                                    builder: (_) => const StatsScreen()),
                              ),
                            ),
                            _smallAction(
                              l10n.instructions,
                              Icons.menu_book_outlined,
                              () => Navigator.push(
                                context,
                                MaterialPageRoute(
                                    builder: (_) => const InstructionsScreen()),
                              ),
                            ),
                            _smallAction(
                              l10n.shareApp,
                              Icons.share_outlined,
                              _shareApp,
                            ),
                          ],
                        ),
                        const SizedBox(height: 22),
                        Text(
                          l10n.brandFooter,
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            color: SegaTokens.textMuted,
                            fontSize: 10.5,
                            letterSpacing: 0.5,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _offlineBanner(AppLocalizations l10n) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      color: SegaTokens.error.withAlpha(22),
      child: Row(
        children: [
          const Icon(Icons.wifi_off, color: SegaTokens.error, size: 17),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              l10n.offlineBanner,
              style: const TextStyle(
                color: SegaTokens.textSecondary,
                fontSize: 11.5,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _accountButton(
      BuildContext context, AccountProvider prov, AppLocalizations l10n) {
    if (!prov.isSignedIn || prov.account == null) {
      return IconButton(
        tooltip: l10n.login,
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const LoginScreen()),
          );
        },
        icon: const Icon(Icons.login, size: 21),
      );
    }

    final path = prov.account!.profilePath;
    final rating = (prov.account!.stats['rating'] ?? 1200) as int;
    return PopupMenuButton<String>(
      offset: const Offset(0, 52),
      color: SegaTokens.surfaceAlt,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(SegaTokens.r14),
        side: BorderSide(color: SegaTokens.gold.withAlpha(80)),
      ),
      itemBuilder: (menuContext) => [
        PopupMenuItem(
          enabled: false,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                prov.account!.name,
                style: const TextStyle(
                  color: SegaTokens.textPrimary,
                  fontWeight: FontWeight.w700,
                  fontSize: 15,
                ),
              ),
              const SizedBox(height: 4),
              Row(
                children: [
                  const Icon(Icons.star, color: SegaTokens.gold, size: 15),
                  const SizedBox(width: 4),
                  Text(
                    rating.toString(),
                    style: const TextStyle(
                      color: SegaTokens.goldLight,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              const SaidiDivider(width: 120),
            ],
          ),
        ),
        _popupItem('profile', Icons.person_outline, l10n.profile),
        _popupItem('stats', Icons.insights_outlined, l10n.statistics),
        _popupItem('account', Icons.manage_accounts_outlined, l10n.account),
        _popupItem('logout', Icons.logout, l10n.logout, danger: true),
      ],
      onSelected: (value) async {
        switch (value) {
          case 'profile':
            Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const ProfileScreen()),
            );
            break;
          case 'stats':
            Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const StatsScreen()),
            );
            break;
          case 'account':
            Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const AccountScreen()),
            );
            break;
          case 'logout':
            await prov.logout();
            if (!context.mounted) return;
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text(l10n.loggedOut)),
            );
            break;
        }
      },
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 4),
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            CircleAvatar(
              radius: 16,
              backgroundColor: SegaTokens.surfaceAlt,
              backgroundImage: avatarProvider(path),
              child: path == null || path.isEmpty
                  ? const Icon(Icons.person,
                      size: 17, color: SegaTokens.goldLight)
                  : null,
            ),
            Positioned(
              right: -2,
              bottom: -2,
              child: Container(
                padding: const EdgeInsets.all(1.5),
                decoration: const BoxDecoration(
                  color: SegaTokens.surface,
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.star,
                    color: SegaTokens.gold, size: 10),
              ),
            ),
          ],
        ),
      ),
    );
  }

  PopupMenuItem<String> _popupItem(String value, IconData icon, String label,
      {bool danger = false}) {
    final color = danger ? SegaTokens.error : SegaTokens.textPrimary;
    return PopupMenuItem<String>(
      value: value,
      child: Row(
        children: [
          Icon(icon,
              color: danger ? SegaTokens.error : SegaTokens.gold, size: 19),
          const SizedBox(width: 9),
          Text(label, style: TextStyle(color: color, fontSize: 13.5)),
        ],
      ),
    );
  }

  Widget _menuCard({
    required String title,
    required String subtitle,
    required IconData icon,
    required Color accent,
    required VoidCallback onTap,
    bool featured = false,
  }) {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(SegaTokens.r18),
        border: Border.all(
            color: accent.withAlpha(featured ? 150 : 80),
            width: featured ? 1.6 : 1.1),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withAlpha(80),
            blurRadius: 16,
            offset: const Offset(0, 7),
          ),
          if (featured)
            BoxShadow(
              color: accent.withAlpha(30),
              blurRadius: 20,
              spreadRadius: 1,
            ),
        ],
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: featured
              ? [accent.withAlpha(50), const Color(0xFF241A2C)]
              : [const Color(0xFF241A2C), const Color(0xFF170F1E)],
        ),
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(SegaTokens.r18),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(14, 14, 12, 14),
            child: Row(
              children: [
                Container(
                  width: 46,
                  height: 46,
                  decoration: BoxDecoration(
                    color: accent.withAlpha(28),
                    borderRadius: BorderRadius.circular(SegaTokens.r14),
                    border: Border.all(color: accent.withAlpha(90)),
                  ),
                  child: Icon(icon, color: accent, size: 24),
                ),
                const SizedBox(width: 13),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: const TextStyle(
                          fontFamily: 'Cairo',
                          fontSize: 17,
                          fontWeight: FontWeight.w800,
                          color: SegaTokens.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        subtitle,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: SegaTokens.textMuted,
                          fontSize: 11.5,
                          height: 1.35,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 6),
                Icon(Icons.chevron_left, color: accent, size: 22),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _smallAction(String label, IconData icon, VoidCallback onTap) {
    return OutlinedButton.icon(
      onPressed: onTap,
      icon: Icon(icon, size: 17),
      label: Text(label, style: const TextStyle(fontSize: 12.5)),
      style: OutlinedButton.styleFrom(
        foregroundColor: SegaTokens.sand,
        side: BorderSide(color: SegaTokens.gold.withAlpha(55)),
        backgroundColor: SegaTokens.surface.withAlpha(90),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(SegaTokens.r24),
        ),
      ),
    );
  }
}
