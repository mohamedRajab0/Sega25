import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';
import '../models/achievement.dart';
import '../models/user.dart';

/// Service for managing user achievements
class AchievementService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  /// Get achievements collection for a user
  CollectionReference _getAchievementsCollection(String userId) {
    return _firestore
        .collection('users')
        .doc(userId)
        .collection('achievements');
  }

  /// Get all achievements for a user
  Future<List<Achievement>> getUserAchievements(String userId) async {
    try {
      final snapshot = await _getAchievementsCollection(userId).get();

      // Get all unlocked achievements
      final unlockedMap = <AchievementType, DateTime>{};
      for (var doc in snapshot.docs) {
        final data = doc.data() as Map<String, dynamic>;
        final achievement = Achievement.fromFirestore(data);
        if (achievement.unlocked) {
          unlockedMap[achievement.type] = achievement.unlockedAt!;
        }
      }

      // Return all achievements with unlock status
      return AchievementType.values.map((type) {
        return Achievement.fromType(
          type,
          unlockedAt: unlockedMap[type],
        );
      }).toList();
    } catch (e) {
      debugPrint('Get user achievements error: $e');
      return [];
    }
  }

  /// Unlock an achievement
  Future<void> unlockAchievement(String userId, AchievementType type) async {
    try {
      final achievement =
          Achievement.fromType(type, unlockedAt: DateTime.now());

      await _getAchievementsCollection(userId)
          .doc(type.name)
          .set(achievement.toFirestore());
    } catch (e) {
      debugPrint('Unlock achievement error: $e');
      rethrow;
    }
  }

  /// Check if achievement is unlocked
  Future<bool> isAchievementUnlocked(
      String userId, AchievementType type) async {
    try {
      final doc = await _getAchievementsCollection(userId).doc(type.name).get();
      return doc.exists;
    } catch (e) {
      debugPrint('Check achievement error: $e');
      return false;
    }
  }

  /// Check and unlock achievements based on user stats
  Future<List<AchievementType>> checkAndUnlockAchievements({
    required String userId,
    required CloudUser user,
    int currentWinStreak = 0,
    String? lastGameMode,
    bool? lastGameWon,
    bool? lastGamePerfect,
  }) async {
    final newlyUnlocked = <AchievementType>[];

    try {
      // Win count achievements
      if (user.wins >= 1) {
        await _tryUnlock(userId, AchievementType.firstWin, newlyUnlocked);
      }
      if (user.wins >= 10) {
        await _tryUnlock(userId, AchievementType.tenWins, newlyUnlocked);
      }
      if (user.wins >= 50) {
        await _tryUnlock(userId, AchievementType.fiftyWins, newlyUnlocked);
      }
      if (user.wins >= 100) {
        await _tryUnlock(userId, AchievementType.hundredWins, newlyUnlocked);
      }

      // Game count achievements
      if (user.totalGames >= 10) {
        await _tryUnlock(userId, AchievementType.playTenGames, newlyUnlocked);
      }
      if (user.totalGames >= 100) {
        await _tryUnlock(
            userId, AchievementType.playHundredGames, newlyUnlocked);
      }

      // Rating achievements
      if (user.rating >= 1400) {
        await _tryUnlock(userId, AchievementType.rating1400, newlyUnlocked);
      }
      if (user.rating >= 1600) {
        await _tryUnlock(userId, AchievementType.rating1600, newlyUnlocked);
      }
      if (user.rating >= 1800) {
        await _tryUnlock(userId, AchievementType.rating1800, newlyUnlocked);
      }
      if (user.rating >= 2000) {
        await _tryUnlock(userId, AchievementType.rating2000, newlyUnlocked);
      }

      // AI difficulty achievements
      if (user.aiEasyWins > 0) {
        await _tryUnlock(userId, AchievementType.beatEasyAI, newlyUnlocked);
      }
      if (user.aiMediumWins > 0) {
        await _tryUnlock(userId, AchievementType.beatMediumAI, newlyUnlocked);
      }
      if (user.aiHardWins > 0) {
        await _tryUnlock(userId, AchievementType.beatHardAI, newlyUnlocked);
      }
      if (user.aiExpertWins > 0) {
        await _tryUnlock(userId, AchievementType.beatExpertAI, newlyUnlocked);
      }

      // Win streak achievements
      if (currentWinStreak >= 3) {
        await _tryUnlock(userId, AchievementType.winStreak3, newlyUnlocked);
      }
      if (currentWinStreak >= 5) {
        await _tryUnlock(userId, AchievementType.winStreak5, newlyUnlocked);
      }
      if (currentWinStreak >= 10) {
        await _tryUnlock(userId, AchievementType.winStreak10, newlyUnlocked);
      }

      // Perfect game achievement
      if (lastGamePerfect == true && lastGameWon == true) {
        await _tryUnlock(userId, AchievementType.perfectGame, newlyUnlocked);
      }

      return newlyUnlocked;
    } catch (e) {
      debugPrint('Check and unlock achievements error: $e');
      return newlyUnlocked;
    }
  }

  /// Helper to try unlocking an achievement
  Future<void> _tryUnlock(
    String userId,
    AchievementType type,
    List<AchievementType> newlyUnlocked,
  ) async {
    final isUnlocked = await isAchievementUnlocked(userId, type);
    if (!isUnlocked) {
      await unlockAchievement(userId, type);
      newlyUnlocked.add(type);
    }
  }

  /// Get achievement progress (percentage of achievements unlocked)
  Future<double> getAchievementProgress(String userId) async {
    try {
      final achievements = await getUserAchievements(userId);
      final unlocked = achievements.where((a) => a.unlocked).length;
      return (unlocked / achievements.length) * 100;
    } catch (e) {
      debugPrint('Get achievement progress error: $e');
      return 0.0;
    }
  }

  /// Get recently unlocked achievements
  Future<List<Achievement>> getRecentlyUnlocked(
    String userId, {
    int limit = 5,
  }) async {
    try {
      final achievements = await getUserAchievements(userId);
      final unlocked = achievements.where((a) => a.unlocked).toList();

      // Sort by unlock date (most recent first)
      unlocked.sort((a, b) => b.unlockedAt!.compareTo(a.unlockedAt!));

      return unlocked.take(limit).toList();
    } catch (e) {
      debugPrint('Get recently unlocked error: $e');
      return [];
    }
  }

  /// Check friend count achievements
  Future<List<AchievementType>> checkFriendAchievements({
    required String userId,
    required int friendCount,
  }) async {
    final newlyUnlocked = <AchievementType>[];

    try {
      if (friendCount >= 1) {
        await _tryUnlock(userId, AchievementType.firstFriend, newlyUnlocked);
      }
      if (friendCount >= 10) {
        await _tryUnlock(userId, AchievementType.tenFriends, newlyUnlocked);
      }

      return newlyUnlocked;
    } catch (e) {
      debugPrint('Check friend achievements error: $e');
      return newlyUnlocked;
    }
  }
}
