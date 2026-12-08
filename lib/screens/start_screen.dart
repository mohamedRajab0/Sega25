import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../l10n/app_localizations.dart';
import '../providers/account_provider.dart';
import '../services/growth_analytics.dart';
import '../services/invite_service.dart';
import '../services/pwa_install.dart';
import '../theme/design_tokens.dart';
import '../theme/saidi_art.dart';
import '../widgets/language_switcher.dart';
import 'auth_login_screen.dart';
import 'auth_signup_screen.dart';
import 'main_menu.dart';
import 'online_lobby.dart';

class StartScreen extends StatefulWidget {
  const StartScreen({super.key});

  @override
  State<StartScreen> createState() => _StartScreenState();
}

class _StartScreenState extends State<StartScreen> {
  bool _inviteStarted = false;

  @override
  void initState() {
    super.initState();
    // Opening an invite link should drop the friend into the room without
    // making them hunt for a button first. The main menu consumes the pending
    // code and auto-joins.
    if (InviteService.pendingRoom != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _enterInvite(context);
      });
    }
  }

  Future<void> _playAsGuest(BuildContext context) async {
    final l10n = AppLocalizations.of(context);
    final accountProv = context.read<AccountProvider>();
    await accountProv.createGuestAccount(name: l10n.guest);

    if (!context.mounted) return;
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (_) => const MainMenuScreen()),
    );
  }

  /// One tap from the first screen to an online match.
  ///
  /// Creates a guest profile silently when needed, then opens the lobby with
  /// quick match already running. This is the main player-acquisition path:
  /// no sign-up, no menu hopping.
  Future<void> _playNow(BuildContext context) async {
    final l10n = AppLocalizations.of(context);
    final accountProv = context.read<AccountProvider>();
    GrowthAnalytics.instance.log('play_now_tapped', data: {'source': 'start'});

    if (accountProv.account == null &&
        accountProv.cloudUser == null &&
        accountProv.userId == null) {
      await accountProv.createGuestAccount(name: l10n.guest);
    }
    if (!context.mounted) return;

    if (accountProv.isOfflineMode) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.offlineOnlineHint)),
      );
      return;
    }

    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (_) => const OnlineLobbyScreen(autoQuickMatch: true),
      ),
    );
  }

  /// Enters through an invite link without wiping an existing profile.
  Future<void> _enterInvite(BuildContext context) async {
    if (_inviteStarted) return;
    _inviteStarted = true;
    final l10n = AppLocalizations.of(context);
    final accountProv = context.read<AccountProvider>();
    if (accountProv.account == null &&
        accountProv.cloudUser == null &&
        accountProv.userId == null) {
      await accountProv.createGuestAccount(name: l10n.guest);
    }
    if (!context.mounted) return;
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (_) => const MainMenuScreen()),
    );
  }

  Future<void> _shareApp(BuildContext context) async {
    final l10n = AppLocalizations.of(context);
    GrowthAnalytics.instance.log('share_app_tapped', data: {'source': 'start'});
    final text = l10n.shareAppMessage(
      InviteService.appLink(ref: GrowthAnalytics.instance.installId),
    );
    final opened = await InviteService.shareOnWhatsApp(text);
    if (opened) return;
    await Clipboard.setData(ClipboardData(text: text));
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(l10n.linkCopied)),
    );
  }

  void _goToAuth(BuildContext context, {bool signup = false}) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) =>
            signup ? const AuthSignupScreen() : const AuthLoginScreen(),
      ),
    );
  }

  Future<void> _installApp(BuildContext context) async {
    final l10n = AppLocalizations.of(context);
    if (PwaInstall.canPrompt) {
      final outcome = await PwaInstall.prompt();
      if (!context.mounted) return;
      if (outcome == 'accepted') {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(l10n.installDone)),
        );
      }
      return;
    }
    if (!context.mounted) return;
    await showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: SegaTokens.surface,
        title: Text(
          l10n.installApp,
          style: const TextStyle(
            fontFamily: 'Cairo',
            color: SegaTokens.goldLight,
            fontWeight: FontWeight.w800,
          ),
        ),
        content: Text(
          l10n.installSteps,
          style: const TextStyle(
            color: SegaTokens.textSecondary,
            height: 1.6,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: Text(l10n.close),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final size = MediaQuery.sizeOf(context);
    final inviteCode = InviteService.pendingRoom;

    return Scaffold(
      body: SaidiBackdrop(
        child: SafeArea(
          child: Stack(
            children: [
              SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(24, 56, 24, 28),
                child: ConstrainedBox(
                  constraints: BoxConstraints(
                    minHeight: size.height -
                        MediaQuery.paddingOf(context).vertical -
                        84,
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const SegaLogo(emblemSize: 156),
                      const SizedBox(height: 18),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 14, vertical: 7),
                        decoration: BoxDecoration(
                          color: SegaTokens.gold.withAlpha(20),
                          borderRadius:
                              BorderRadius.circular(SegaTokens.r24),
                          border:
                              Border.all(color: SegaTokens.gold.withAlpha(90)),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(Icons.auto_awesome,
                                color: SegaTokens.gold, size: 15),
                            const SizedBox(width: 7),
                            Flexible(
                              child: Text(
                                l10n.heritageBadge,
                                textAlign: TextAlign.center,
                                style: const TextStyle(
                                  color: SegaTokens.goldLight,
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 16),
                      Text(
                        l10n.startWelcome,
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          color: SegaTokens.textPrimary,
                          fontSize: 17,
                          height: 1.5,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        l10n.startSubtitle,
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          color: SegaTokens.textMuted,
                          fontSize: 12.5,
                        ),
                      ),
                      if (inviteCode != null) ...[
                        const SizedBox(height: 18),
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              begin: Alignment.topRight,
                              end: Alignment.bottomLeft,
                              colors: [
                                SegaTokens.gold.withAlpha(30),
                                SegaTokens.surfaceAlt,
                              ],
                            ),
                            borderRadius:
                                BorderRadius.circular(SegaTokens.r16),
                            border: Border.all(
                              color: SegaTokens.gold.withAlpha(140),
                            ),
                          ),
                          child: Column(
                            children: [
                              Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  const Icon(Icons.celebration_outlined,
                                      color: SegaTokens.gold, size: 20),
                                  const SizedBox(width: 8),
                                  Flexible(
                                    child: Text(
                                      l10n.inviteTitle,
                                      textAlign: TextAlign.center,
                                      style: const TextStyle(
                                        fontFamily: 'Cairo',
                                        color: SegaTokens.goldLight,
                                        fontSize: 16,
                                        fontWeight: FontWeight.w800,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 6),
                              Text(
                                l10n.inviteBody(inviteCode),
                                textAlign: TextAlign.center,
                                style: const TextStyle(
                                  color: SegaTokens.textSecondary,
                                  fontSize: 12.5,
                                  height: 1.45,
                                ),
                              ),
                              const SizedBox(height: 12),
                              SaidiButton(
                                label: l10n.joinMatchNow,
                                icon: Icons.sports_esports_outlined,
                                onPressed: () => _enterInvite(context),
                              ),
                            ],
                          ),
                        ),
                      ],
                      const SizedBox(height: 30),
                      SaidiButton(
                        label: l10n.playNow,
                        icon: Icons.bolt,
                        onPressed: () => _playNow(context),
                      ),
                      const SizedBox(height: 12),
                      SaidiOutlineButton(
                        label: l10n.signInOrUp,
                        icon: Icons.person_add_alt_1_outlined,
                        onPressed: () => _goToAuth(context),
                      ),
                      const SizedBox(height: 6),
                      TextButton.icon(
                        onPressed: () => _playAsGuest(context),
                        icon: const Icon(Icons.play_circle_outline, size: 18),
                        label: Text(l10n.playAsGuest),
                        style: TextButton.styleFrom(
                          foregroundColor: SegaTokens.sand,
                          textStyle: const TextStyle(
                            fontFamily: 'Cairo',
                            fontSize: 13,
                          ),
                        ),
                      ),
                      if (kIsWeb && !PwaInstall.isStandalone) ...[
                        const SizedBox(height: 4),
                        TextButton.icon(
                          onPressed: () => _installApp(context),
                          icon: const Icon(
                            Icons.add_to_home_screen,
                            size: 18,
                          ),
                          label: Text(l10n.installApp),
                          style: TextButton.styleFrom(
                            foregroundColor: SegaTokens.nileLight,
                            textStyle: const TextStyle(
                              fontFamily: 'Cairo',
                              fontSize: 12.5,
                            ),
                          ),
                        ),
                      ],
                      TextButton.icon(
                        onPressed: () => _shareApp(context),
                        icon: const Icon(Icons.share_outlined, size: 18),
                        label: Text(l10n.shareApp),
                        style: TextButton.styleFrom(
                          foregroundColor: SegaTokens.goldLight,
                          textStyle: const TextStyle(
                            fontFamily: 'Cairo',
                            fontSize: 12.5,
                          ),
                        ),
                      ),
                      const SizedBox(height: 10),
                      TextButton(
                        onPressed: () {
                          Navigator.pushReplacement(
                            context,
                            MaterialPageRoute(
                              builder: (_) => const MainMenuScreen(),
                            ),
                          );
                        },
                        child: Text(
                          l10n.skipToMenu,
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            color: SegaTokens.textMuted,
                            fontSize: 12.5,
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),
                      const SaidiDivider(width: 130),
                      const SizedBox(height: 10),
                      Text(
                        l10n.brandFooter,
                        style: const TextStyle(
                          color: SegaTokens.textMuted,
                          fontSize: 10.5,
                          letterSpacing: 0.6,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              // Keep the switcher above the scroll view so it stays tappable.
              const Positioned(
                top: 8,
                left: 8,
                right: 8,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [LanguageSwitcher()],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
