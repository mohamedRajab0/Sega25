import 'package:flutter/material.dart';
import '../models/enums.dart';
import 'package:provider/provider.dart';
import '../l10n/app_localizations.dart';
import 'game_screen.dart';
import 'online_lobby.dart';
import 'instructions.dart';
import 'account_screen.dart';
import 'login_screen.dart';
import '../providers/account_provider.dart';
import '../utils/avatar_provider.dart';
import 'stats_screen.dart';
import 'signup_screen.dart';
import 'profile_screen.dart';
import '../widgets/language_switcher.dart';

class MainMenuScreen extends StatefulWidget {
  const MainMenuScreen({super.key});

  @override
  State<MainMenuScreen> createState() => _MainMenuScreenState();
}

class _MainMenuScreenState extends State<MainMenuScreen>
    with TickerProviderStateMixin {
  late AnimationController _logoController;
  late AnimationController _buttonController;
  late Animation<double> _logoAnimation;
  late Animation<double> _buttonAnimation;

  @override
  void initState() {
    super.initState();
    _logoController =
        AnimationController(vsync: this, duration: const Duration(seconds: 2));
    _buttonController = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 800));
    _logoAnimation =
        CurvedAnimation(parent: _logoController, curve: Curves.elasticOut);
    _buttonAnimation =
        CurvedAnimation(parent: _buttonController, curve: Curves.easeOutBack);
    _logoController.forward();
    Future.delayed(
        const Duration(milliseconds: 500), () => _buttonController.forward());
  }

  @override
  void dispose() {
    _logoController.dispose();
    _buttonController.dispose();
    super.dispose();
  }

  void _startGame(GameMode mode, {Difficulty? difficulty}) {
    Navigator.push(
        context,
        MaterialPageRoute(
            builder: (_) => GameScreen(mode: mode, difficulty: difficulty)));
  }

  void _showDifficultyDialog() {
    final l10n = AppLocalizations.of(context);
    showDialog(
      context: context,
      builder: (context) => Dialog(
        backgroundColor: const Color(0xFF1A1A1E),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            Text(l10n.selectDifficulty,
                style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFFFFC857))),
            const SizedBox(height: 10),
            _diffTile(l10n.easy, Difficulty.easy),
            _diffTile(l10n.medium, Difficulty.medium),
            _diffTile(l10n.hard, Difficulty.hard),
            _diffTile(l10n.expert, Difficulty.expert),
          ]),
        ),
      ),
    );
  }

  Widget _diffTile(String title, Difficulty d) {
    return ListTile(
      onTap: () {
        Navigator.pop(context);
        _startGame(GameMode.singlePlayer, difficulty: d);
      },
      title: Text(title, style: const TextStyle(color: Colors.white)),
      trailing: const Icon(Icons.chevron_right, color: Color(0xFFFFC857)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final accountProv = context.watch<AccountProvider>();
    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.appName),
        actions: [
          const LanguageSwitcher(),
          const SizedBox(width: 8),
          Consumer<AccountProvider>(builder: (_, prov, __) {
            if (prov.isSignedIn && prov.account != null) {
              final path = prov.account!.profilePath;
              final rating = (prov.account!.stats['rating'] ?? 1200) as int;
              return PopupMenuButton<String>(
                offset: const Offset(0, 50),
                color: const Color(0xFF1A1A1E),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12)),
                itemBuilder: (context) => [
                  PopupMenuItem(
                    enabled: false,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          prov.account!.name,
                          style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Row(
                          children: [
                            const Icon(Icons.star,
                                color: Color(0xFFFFC857), size: 16),
                            const SizedBox(width: 4),
                            Text(
                              rating.toString(),
                              style: const TextStyle(color: Color(0xFFFFC857)),
                            ),
                          ],
                        ),
                        const Divider(color: Colors.white24),
                      ],
                    ),
                  ),
                  PopupMenuItem(
                    value: 'profile',
                    child: Row(
                      children: [
                        const Icon(Icons.person, color: Color(0xFFFFC857)),
                        const SizedBox(width: 8),
                        Text(l10n.profile,
                            style: const TextStyle(color: Colors.white)),
                      ],
                    ),
                  ),
                  PopupMenuItem(
                    value: 'stats',
                    child: Row(
                      children: [
                        const Icon(Icons.bar_chart, color: Color(0xFFFFC857)),
                        const SizedBox(width: 8),
                        Text(l10n.statistics,
                            style: const TextStyle(color: Colors.white)),
                      ],
                    ),
                  ),
                  PopupMenuItem(
                    value: 'logout',
                    child: Row(
                      children: [
                        const Icon(Icons.logout, color: Colors.red),
                        const SizedBox(width: 8),
                        Text(l10n.logout,
                            style: const TextStyle(color: Colors.red)),
                      ],
                    ),
                  ),
                ],
                onSelected: (value) async {
                  if (value == 'logout') {
                    await prov.logout();
                    if (context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text(l10n.loggedOut)),
                      );
                    }
                  } else if (value == 'profile') {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => const ProfileScreen()),
                    );
                  } else if (value == 'stats') {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => const StatsScreen()),
                    );
                  }
                },
                child: Row(
                  children: [
                    CircleAvatar(
                      radius: 16,
                      backgroundImage: avatarProvider(path),
                      child: path == null || path.isEmpty
                          ? const Icon(Icons.person, size: 16)
                          : null,
                    ),
                    const SizedBox(width: 8),
                    Text(
                      prov.account!.name,
                      style: const TextStyle(color: Colors.white),
                    ),
                    const SizedBox(width: 4),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 6, vertical: 2),
                      decoration: BoxDecoration(
                        color: const Color(0xFFFFC857).withOpacity(0.2),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Row(
                        children: [
                          const Icon(Icons.star,
                              color: Color(0xFFFFC857), size: 12),
                          const SizedBox(width: 2),
                          Text(
                            rating.toString(),
                            style: const TextStyle(
                              color: Color(0xFFFFC857),
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                  ],
                ),
              );
            }
            return Row(children: [
              TextButton(
                  onPressed: () {
                    Navigator.push(context,
                        MaterialPageRoute(builder: (_) => const LoginScreen()));
                  },
                  child: Text(l10n.login,
                      style: const TextStyle(color: Colors.white))),
              TextButton(
                  onPressed: () {
                    Navigator.push(
                        context,
                        MaterialPageRoute(
                            builder: (_) => const SignupScreen()));
                  },
                  child: Text(l10n.signup,
                      style: const TextStyle(color: Colors.white)))
            ]);
          })
        ],
      ),
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                Color(0xFF0D0D0D),
                Color(0xFF1A1A1A),
                Color(0xFF2D2D2D)
              ]),
        ),
        child: SafeArea(
          child: Column(
            children: [
              if (accountProv.isOfflineMode) ...[
                Container(
                  width: double.infinity,
                  padding:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  color: Colors.red.withOpacity(0.15),
                  child: Row(
                    children: [
                      const Icon(Icons.wifi_off,
                          color: Colors.redAccent, size: 18),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          'وضع أوفلاين: الاتصال بالسيرفر غير متاح الآن، سيتم تعطيل اللعب الأونلاين مؤقتًا.',
                          style: const TextStyle(
                            color: Colors.white70,
                            fontSize: 12,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
              Expanded(
                flex: 3,
                child: Center(
                  child: AnimatedBuilder(
                    animation: _logoAnimation,
                    builder: (_, __) => Transform.scale(
                      scale: _logoAnimation.value,
                      child: Column(mainAxisSize: MainAxisSize.min, children: [
                        Container(
                          padding: const EdgeInsets.all(20),
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            gradient: const RadialGradient(
                                colors: [Color(0xFFFFC857), Color(0xFFFF8A00)]),
                            boxShadow: [
                              BoxShadow(
                                  color: const Color(0xFFFFC857)
                                      .withAlpha((0.3 * 255).round()),
                                  blurRadius: 30,
                                  spreadRadius: 5)
                            ],
                          ),
                          child: const Icon(Icons.extension,
                              size: 80, color: Colors.black),
                        ),
                        const SizedBox(height: 20),
                        Text(l10n.appName,
                            style: const TextStyle(
                                fontSize: 44,
                                fontWeight: FontWeight.bold,
                                color: Color(0xFFFFC857))),
                        const SizedBox(height: 8),
                        Text(l10n.strategyGame,
                            style: TextStyle(
                                color: Colors.white
                                    .withAlpha((0.8 * 255).round()))),
                        const SizedBox(height: 8),
                        Consumer<AccountProvider>(
                          builder: (_, prov, __) => prov.account != null
                              ? Text('${l10n.welcome} ${prov.account!.name}',
                                  style: TextStyle(
                                      color: Colors.white
                                          .withAlpha((0.85 * 255).round())))
                              : const SizedBox.shrink(),
                        ),
                      ]),
                    ),
                  ),
                ),
              ),
              Expanded(
                flex: 2,
                child: AnimatedBuilder(
                  animation: _buttonAnimation,
                  builder: (_, __) => Transform.translate(
                    offset: Offset(0, 50 * (1 - _buttonAnimation.value)),
                    child: Opacity(
                      opacity: _buttonAnimation.value.clamp(0.0, 1.0),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 28),
                        child: SingleChildScrollView(
                          child: Column(children: [
                            _menuBtn(l10n.playVsAi, l10n.selectDifficulty,
                                Icons.person, () => _showDifficultyDialog()),
                            const SizedBox(height: 12),
                            _menuBtn(
                                l10n.playLocal,
                                l10n.playLocal,
                                Icons.people,
                                () => _startGame(GameMode.twoPlayer)),
                            const SizedBox(height: 12),
                            _menuBtn(
                              l10n.playOnline,
                              accountProv.isOfflineMode
                                  ? 'متاح فقط عند الاتصال بالإنترنت'
                                  : l10n.playOnline,
                              Icons.wifi,
                              () {
                                if (accountProv.isOfflineMode) {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    const SnackBar(
                                      content: Text(
                                        'لا يمكن اللعب أونلاين حاليًا. تأكد من اتصالك بالإنترنت ثم حاول مرة أخرى.',
                                      ),
                                    ),
                                  );
                                  return;
                                }
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (_) => const OnlineLobbyScreen(),
                                  ),
                                );
                              },
                            ),
                            const SizedBox(height: 18),
                            _outlineBtn(l10n.account, Icons.person_outline, () {
                              Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                      builder: (_) => const AccountScreen()));
                            }),
                            const SizedBox(height: 12),
                            _outlineBtn(l10n.statistics, Icons.insights, () {
                              Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                      builder: (_) => const StatsScreen()));
                            }),
                            const SizedBox(height: 12),
                            _outlineBtn(l10n.instructions, Icons.help_outline,
                                () {
                              Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                      builder: (_) =>
                                          const InstructionsScreen()));
                            }),
                          ]),
                        ),
                      ),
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

  Widget _menuBtn(String title, String sub, IconData icon, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          gradient: const LinearGradient(
              colors: [Color(0xFF667EEA), Color(0xFF764BA2)]),
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
                color: const Color(0xFF667EEA).withAlpha((0.25 * 255).round()),
                blurRadius: 14,
                offset: const Offset(0, 6))
          ],
        ),
        child: Row(children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
                color: Colors.white.withAlpha((0.2 * 255).round()),
                borderRadius: BorderRadius.circular(10)),
            child: Icon(icon, color: Colors.white),
          ),
          const SizedBox(width: 12),
          Expanded(
            child:
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(title,
                  style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Colors.white)),
              Text(sub,
                  style: TextStyle(
                      color: Colors.white.withAlpha((0.85 * 255).round()))),
            ]),
          ),
          const Icon(Icons.arrow_forward_ios, color: Colors.white70, size: 16),
        ]),
      ),
    );
  }

  Widget _outlineBtn(String title, IconData icon, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          border: Border.all(color: const Color(0xFF667EEA), width: 2),
          borderRadius: BorderRadius.circular(16),
        ),
        child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
          Icon(icon, color: const Color(0xFF667EEA)),
          const SizedBox(width: 8),
          Text(title,
              style: const TextStyle(
                  color: Color(0xFF667EEA), fontWeight: FontWeight.w600)),
        ]),
      ),
    );
  }
}
