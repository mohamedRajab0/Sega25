import 'dart:convert';
import 'dart:math';

import 'package:crypto/crypto.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/player_account.dart';
import '../models/enums.dart';
import '../models/match_record.dart';
import '../models/user.dart';
import '../services/auth_service.dart';
import '../services/user_service.dart';
import '../services/match_history_service.dart';
import '../models/cloud_match_record.dart';

class AccountProvider extends ChangeNotifier {
  static const _prefsKey = 'player_account';
  static const _pwdKeyPrefix = 'pwd_';

  final FlutterSecureStorage _secure = const FlutterSecureStorage();
  final AuthService _authService = AuthService();
  final UserService _userService = UserService();
  final MatchHistoryService _matchHistoryService = MatchHistoryService();

  PlayerAccount? _account;
  CloudUser? _cloudUser;
  bool _signedIn = false;
  final bool _useCloudSync = true; // Toggle for cloud features
  String? _lastAuthError;
  bool _offlineMode = false;

  PlayerAccount? get account => _account;
  CloudUser? get cloudUser => _cloudUser;
  bool get isSignedIn => _signedIn;
  bool get useCloudSync => _useCloudSync;
  String? get userId => _authService.currentUserId;
  String? get lastAuthError => _lastAuthError;
  bool get isOfflineMode => _offlineMode;

  AccountProvider() {
    _load();
    _setupAuthListener();
  }

  /// Listen to Firebase Auth state changes
  void _setupAuthListener() {
    _authService.authStateChanges.listen((User? user) async {
      if (user != null && _useCloudSync) {
        // User signed in - load cloud profile
        await _loadCloudUser(user.uid);
      } else if (user == null) {
        // User signed out
        _cloudUser = null;
        notifyListeners();
      }
    });
  }

  /// Load cloud user profile
  Future<void> _loadCloudUser(String userId) async {
    try {
      _cloudUser = await _userService.getUser(userId);
      _offlineMode = false;
      notifyListeners();
    } catch (e) {
      debugPrint('Load cloud user error: $e');
      // When offline or Firestore is unavailable, keep local play working.
      // If there is no local account yet, fall back to a simple guest profile.
      if (_account == null) {
        _account = PlayerAccount(name: 'ضيف', email: '', age: 0);
        await _save();
      }
      _offlineMode = true;
      notifyListeners();
    }
  }

  Future<void> _load() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_prefsKey);
    if (raw != null) {
      try {
        final map = jsonDecode(raw) as Map<String, dynamic>;
        _account = PlayerAccount.fromJson(map);
        notifyListeners();
      } catch (_) {}
    }
  }

  Future<void> _save() async {
    final prefs = await SharedPreferences.getInstance();
    if (_account == null) {
      await prefs.remove(_prefsKey);
      return;
    }
    await prefs.setString(_prefsKey, jsonEncode(_account!.toJson()));
  }

  String _randomSalt([int length = 16]) {
    final r = Random.secure();
    const chars = 'abcdefghijklmnopqrstuvwxyz0123456789';
    return List.generate(length, (_) => chars[r.nextInt(chars.length)]).join();
  }

  String _hash(String salt, String password) {
    final bytes = utf8.encode(salt + password);
    final digest = sha256.convert(bytes);
    return digest.toString();
  }

  Future<void> _storePassword(String name, String salt, String hash) async {
    final key = '$_pwdKeyPrefix$name';
    final value = jsonEncode({'salt': salt, 'hash': hash});
    await _secure.write(key: key, value: value);
  }

  Future<Map<String, String>?> _readPassword(String name) async {
    final key = '$_pwdKeyPrefix$name';
    final v = await _secure.read(key: key);
    if (v == null) return null;
    try {
      final map = jsonDecode(v) as Map<String, dynamic>;
      return {'salt': map['salt'] as String, 'hash': map['hash'] as String};
    } catch (_) {
      return null;
    }
  }

  /// Sign up with Firebase Auth (cloud mode)
  Future<bool> signUpCloud({
    required String name,
    required String email,
    required int age,
    required String password,
    String? profilePath,
  }) async {
    try {
      _lastAuthError = null;
      // Create Firebase Auth account
      final userId = await _authService.signUp(
        email: email,
        password: password,
        displayName: name,
      );

      if (userId == null) return false;

      // Create cloud user profile
      final cloudUser = CloudUser(
        userId: userId,
        displayName: name,
        email: email,
        photoURL: profilePath,
      );

      await _userService.createUser(cloudUser);
      await _userService.setOnlineStatus(userId, true);

      // Also create local account for backward compatibility
      _account = PlayerAccount(
        name: name,
        email: email,
        age: age,
        profilePath: profilePath,
      );
      await _save();

      _cloudUser = cloudUser;
      _signedIn = true;
      notifyListeners();
      return true;
    } on FirebaseAuthException catch (e) {
      final msg = AuthService.getErrorMessage(e);
      debugPrint('Sign up error: $msg');
      _lastAuthError = msg;
      return false;
    } catch (e) {
      debugPrint('Sign up error: $e');
      _lastAuthError =
          'حدث خطأ غير متوقع أثناء إنشاء الحساب. حاول مرة أخرى.';
      return false;
    }
  }

  /// Login with Firebase Auth (cloud mode)
  Future<bool> loginCloud({
    required String email,
    required String password,
  }) async {
    try {
      _lastAuthError = null;
      final userId = await _authService.signIn(
        email: email,
        password: password,
      );

      if (userId == null) return false;

      // Load cloud user
      await _loadCloudUser(userId);
      await _userService.setOnlineStatus(userId, true);

      // Sync to local account
      if (_cloudUser != null) {
        _account = PlayerAccount(
          name: _cloudUser!.displayName,
          email: _cloudUser!.email,
          age: 0, // Age not stored in cloud
          profilePath: _cloudUser!.photoURL,
        );
        // Sync stats from cloud
        _account!.stats = {
          'rating': _cloudUser!.rating,
          'bestRating': _cloudUser!.bestRating,
          'games': _cloudUser!.totalGames,
          'wins': _cloudUser!.wins,
          'losses': _cloudUser!.losses,
          'draws': _cloudUser!.draws,
          'aiGames': _cloudUser!.aiGames,
          'localGames': _cloudUser!.localGames,
          'onlineGames': _cloudUser!.onlineGames,
          'ai_easy_wins': _cloudUser!.aiEasyWins,
          'ai_easy_losses': _cloudUser!.aiEasyLosses,
          'ai_medium_wins': _cloudUser!.aiMediumWins,
          'ai_medium_losses': _cloudUser!.aiMediumLosses,
          'ai_hard_wins': _cloudUser!.aiHardWins,
          'ai_hard_losses': _cloudUser!.aiHardLosses,
          'ai_expert_wins': _cloudUser!.aiExpertWins,
          'ai_expert_losses': _cloudUser!.aiExpertLosses,
        };
        await _save();
      }

      _signedIn = true;
      notifyListeners();
      return true;
    } on FirebaseAuthException catch (e) {
      final msg = AuthService.getErrorMessage(e);
      debugPrint('Login error: $msg');
      _lastAuthError = msg;
      return false;
    } catch (e) {
      debugPrint('Login error: $e');
      _lastAuthError =
          'حدث خطأ غير متوقع أثناء تسجيل الدخول. حاول مرة أخرى.';
      return false;
    }
  }

  /// Sign up with local storage (legacy mode)
  Future<bool> signUp(String name, String email, int age, String password,
      {String? profilePath}) async {
    if (_useCloudSync) {
      return signUpCloud(
        name: name,
        email: email,
        age: age,
        password: password,
        profilePath: profilePath,
      );
    }

    // Legacy local-only mode
    final salt = _randomSalt();
    final hash = _hash(salt, password);
    _account = PlayerAccount(
        name: name, email: email, age: age, profilePath: profilePath);
    await _save();
    await _storePassword(name, salt, hash);
    _signedIn = true;
    notifyListeners();
    return true;
  }

  /// Login (local or cloud based on mode)
  Future<bool> login(String nameOrEmail, String password) async {
    if (_useCloudSync && nameOrEmail.contains('@')) {
      return loginCloud(email: nameOrEmail, password: password);
    }

    // Legacy local login
    final stored = await _readPassword(nameOrEmail);
    if (stored == null) return false;
    final computed = _hash(stored['salt']!, password);
    if (computed == stored['hash']) {
      // load account data if exists
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(_prefsKey);
      if (raw != null) {
        try {
          final map = jsonDecode(raw) as Map<String, dynamic>;
          if (map['name'] == nameOrEmail) {
            _account = PlayerAccount.fromJson(map);
          }
        } catch (_) {}
      }
      _signedIn = true;
      notifyListeners();
      return true;
    }
    return false;
  }

  Future<void> changePassword(
      String currentPassword, String newPassword) async {
    if (_useCloudSync && _authService.isSignedIn) {
      // Cloud password change
      await _authService.changePassword(
        currentPassword: currentPassword,
        newPassword: newPassword,
      );
    } else if (_account != null) {
      // Legacy local password change
      final salt = _randomSalt();
      final hash = _hash(salt, newPassword);
      await _storePassword(_account!.name, salt, hash);
    }
  }

  Future<void> logout() async {
    // Sign out from Firebase
    if (_authService.isSignedIn) {
      final userId = _authService.currentUserId;
      if (userId != null) {
        await _userService.setOnlineStatus(userId, false);
      }
      await _authService.signOut();
    }

    _signedIn = false;
    _cloudUser = null;
    notifyListeners();
  }

  Future<void> setAccount(PlayerAccount a) async {
    _account = a;
    await _save();
    notifyListeners();
  }

  Future<void> setProfilePath(String? path) async {
    _account ??= PlayerAccount(name: '', email: '', age: 0);
    _account!.profilePath = path;
    await _save();
    notifyListeners();
  }

  /// Create or switch to a local guest account (not registered in the cloud)
  Future<void> createGuestAccount({String name = 'Guest'}) async {
    _account = PlayerAccount(
      name: name,
      email: '',
      age: 0,
    );
    await _save();
    notifyListeners();
  }

  Future<void> clear() async {
    _account = null;
    await _save();
    notifyListeners();
  }

  // --- Stats helpers ---
  int _getRating() {
    final r = (_account?.stats['rating'] ?? 1200) as int;
    return r;
  }

  Future<void> _setRating(int r) async {
    _account ??= PlayerAccount(name: '', email: '', age: 0);
    _account!.stats['rating'] = r;
    final best = (_account!.stats['bestRating'] ?? r) as int;
    if (r > best) _account!.stats['bestRating'] = r;
    await _save();
    notifyListeners();
  }

  int _kFactor(GameMode mode) {
    switch (mode) {
      case GameMode.singlePlayer:
        return 40;
      case GameMode.twoPlayer:
        return 20;
      case GameMode.online:
        return 32;
    }
  }

  int _aiRating(Difficulty? d) {
    switch (d) {
      case Difficulty.easy:
        return 800;
      case Difficulty.medium:
        return 1200;
      case Difficulty.hard:
        return 1600;
      case Difficulty.expert:
        return 2000;
      default:
        return 1200;
    }
  }

  Future<void> recordGameResult({
    required GameMode mode,
    Difficulty? difficulty,
    required bool humanWon,
    required bool draw,
  }) async {
    _account ??= PlayerAccount(name: '', email: '', age: 0);
    final s = _account!.stats;
    s['games'] = (s['games'] ?? 0) + 1;
    if (draw) {
      s['draws'] = (s['draws'] ?? 0) + 1;
    } else if (humanWon) {
      s['wins'] = (s['wins'] ?? 0) + 1;
    } else {
      s['losses'] = (s['losses'] ?? 0) + 1;
    }

    final ratingBefore = _getRating();
    String opponent = '';
    String modeStr = '';

    // breakdown
    switch (mode) {
      case GameMode.singlePlayer:
        s['aiGames'] = (s['aiGames'] ?? 0) + 1;
        final diffName = (difficulty ?? Difficulty.medium).name;
        opponent = 'AI ($diffName)';
        modeStr = 'ai_$diffName';
        final key =
            'ai_${diffName}_${humanWon ? 'wins' : draw ? 'draws' : 'losses'}';
        s[key] = (s[key] ?? 0) + 1;
        // rating vs AI
        final r = _getRating();
        final opp = _aiRating(difficulty);
        final exp = 1.0 / (1.0 + pow(10.0, ((opp - r) / 400.0)));
        final score = draw ? 0.5 : (humanWon ? 1.0 : 0.0);
        final k = _kFactor(mode);
        final newR = (r + k * (score - exp)).round();
        await _setRating(newR);
        break;
      case GameMode.twoPlayer:
        s['localGames'] = (s['localGames'] ?? 0) + 1;
        opponent = 'Local Player';
        modeStr = 'local';
        break;
      case GameMode.online:
        s['onlineGames'] = (s['onlineGames'] ?? 0) + 1;
        opponent = 'Online Player';
        modeStr = 'online';
        break;
    }

    // Add match record
    final ratingAfter = _getRating();
    final match = MatchRecord(
      opponent: opponent,
      result: draw ? 'draw' : (humanWon ? 'win' : 'loss'),
      ratingBefore: ratingBefore,
      ratingAfter: ratingAfter,
      mode: modeStr,
      timestamp: DateTime.now(),
    );

    final history = (s['matchHistory'] as List?)
            ?.map((e) => MatchRecord.fromJson(e as Map<String, dynamic>))
            .toList() ??
        <MatchRecord>[];
    history.insert(0, match);
    // Keep last 50 matches
    if (history.length > 50) history.removeRange(50, history.length);
    s['matchHistory'] = history.map((e) => e.toJson()).toList();

    await _save();

    // Sync to cloud if enabled
    if (_useCloudSync && _authService.isSignedIn && _cloudUser != null) {
      await _syncStatsToCloud(
        result: draw ? 'draw' : (humanWon ? 'win' : 'loss'),
        mode: modeStr,
        newRating: ratingAfter,
      );
    }

    notifyListeners();
  }

  /// Sync stats to cloud after a game
  Future<void> _syncStatsToCloud({
    required String result,
    required String mode,
    required int newRating,
  }) async {
    try {
      final userId = _authService.currentUserId;
      if (userId == null) return;

      await _userService.updateGameStats(
        userId: userId,
        result: result,
        mode: mode,
        newRating: newRating,
      );

      // Reload cloud user to get updated stats
      await _loadCloudUser(userId);
    } catch (e) {
      debugPrint('Sync stats to cloud error: $e');
    }
  }

  /// Save match to cloud history
  Future<void> saveCloudMatch({
    required String opponentId,
    required String opponentName,
    String? opponentPhoto,
    required String winner,
    required String mode,
    required int player1RatingBefore,
    required int player2RatingBefore,
    required int player1RatingAfter,
    required int player2RatingAfter,
    int totalMoves = 0,
    Duration? gameDuration,
    Map<String, dynamic>? finalGameState,
  }) async {
    try {
      if (!_useCloudSync || !_authService.isSignedIn || _cloudUser == null) {
        return;
      }

      final userId = _authService.currentUserId!;
      final match = CloudMatchRecord(
        matchId: '',
        player1Id: userId,
        player2Id: opponentId,
        player1Name: _cloudUser!.displayName,
        player2Name: opponentName,
        player1Photo: _cloudUser!.photoURL,
        player2Photo: opponentPhoto,
        winner: winner,
        mode: mode,
        player1RatingBefore: player1RatingBefore,
        player2RatingBefore: player2RatingBefore,
        player1RatingAfter: player1RatingAfter,
        player2RatingAfter: player2RatingAfter,
        totalMoves: totalMoves,
        gameDuration: gameDuration,
        finalGameState: finalGameState,
      );

      await _matchHistoryService.createMatch(match);
    } catch (e) {
      debugPrint('Save cloud match error: $e');
    }
  }

  List<MatchRecord> getMatchHistory() {
    final s = _account?.stats ?? {};
    final list = s['matchHistory'] as List?;
    if (list == null) return [];
    return list
        .map((e) => MatchRecord.fromJson(e as Map<String, dynamic>))
        .toList();
  }
}
