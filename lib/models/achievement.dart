import 'package:cloud_firestore/cloud_firestore.dart';

/// Achievement types
enum AchievementType {
  firstWin,
  tenWins,
  fiftyWins,
  hundredWins,
  beatEasyAI,
  beatMediumAI,
  beatHardAI,
  beatExpertAI,
  winStreak3,
  winStreak5,
  winStreak10,
  rating1400,
  rating1600,
  rating1800,
  rating2000,
  playTenGames,
  playHundredGames,
  firstFriend,
  tenFriends,
  perfectGame, // Win without losing any pieces
}

/// Achievement model
class Achievement {
  final AchievementType type;
  final String title;
  final String description;
  final String icon;
  final DateTime? unlockedAt;
  final bool unlocked;

  Achievement({
    required this.type,
    required this.title,
    required this.description,
    required this.icon,
    this.unlockedAt,
    this.unlocked = false,
  });

  factory Achievement.fromType(AchievementType type, {DateTime? unlockedAt}) {
    final data = _achievementData[type]!;
    return Achievement(
      type: type,
      title: data['title'] as String,
      description: data['description'] as String,
      icon: data['icon'] as String,
      unlockedAt: unlockedAt,
      unlocked: unlockedAt != null,
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'type': type.name,
      'unlockedAt': unlockedAt != null ? Timestamp.fromDate(unlockedAt!) : null,
    };
  }

  factory Achievement.fromFirestore(Map<String, dynamic> data) {
    final typeStr = data['type'] as String;
    final type = AchievementType.values.firstWhere(
      (e) => e.name == typeStr,
      orElse: () => AchievementType.firstWin,
    );

    return Achievement.fromType(
      type,
      unlockedAt: (data['unlockedAt'] as Timestamp?)?.toDate(),
    );
  }

  static final Map<AchievementType, Map<String, String>> _achievementData = {
    AchievementType.firstWin: {
      'title': 'First Victory',
      'description': 'Win your first game',
      'icon': '🏆',
    },
    AchievementType.tenWins: {
      'title': 'Seasoned Player',
      'description': 'Win 10 games',
      'icon': '🎖️',
    },
    AchievementType.fiftyWins: {
      'title': 'Veteran',
      'description': 'Win 50 games',
      'icon': '🥇',
    },
    AchievementType.hundredWins: {
      'title': 'Champion',
      'description': 'Win 100 games',
      'icon': '👑',
    },
    AchievementType.beatEasyAI: {
      'title': 'AI Novice',
      'description': 'Defeat the Easy AI',
      'icon': '🤖',
    },
    AchievementType.beatMediumAI: {
      'title': 'AI Challenger',
      'description': 'Defeat the Medium AI',
      'icon': '🎮',
    },
    AchievementType.beatHardAI: {
      'title': 'AI Master',
      'description': 'Defeat the Hard AI',
      'icon': '🎯',
    },
    AchievementType.beatExpertAI: {
      'title': 'AI Conqueror',
      'description': 'Defeat the Expert AI',
      'icon': '⚡',
    },
    AchievementType.winStreak3: {
      'title': 'Hot Streak',
      'description': 'Win 3 games in a row',
      'icon': '🔥',
    },
    AchievementType.winStreak5: {
      'title': 'Unstoppable',
      'description': 'Win 5 games in a row',
      'icon': '💪',
    },
    AchievementType.winStreak10: {
      'title': 'Legendary',
      'description': 'Win 10 games in a row',
      'icon': '⭐',
    },
    AchievementType.rating1400: {
      'title': 'Expert',
      'description': 'Reach 1400 rating',
      'icon': '📈',
    },
    AchievementType.rating1600: {
      'title': 'Master',
      'description': 'Reach 1600 rating',
      'icon': '🎓',
    },
    AchievementType.rating1800: {
      'title': 'Grandmaster',
      'description': 'Reach 1800 rating',
      'icon': '💎',
    },
    AchievementType.rating2000: {
      'title': 'Elite',
      'description': 'Reach 2000 rating',
      'icon': '🌟',
    },
    AchievementType.playTenGames: {
      'title': 'Getting Started',
      'description': 'Play 10 games',
      'icon': '🎲',
    },
    AchievementType.playHundredGames: {
      'title': 'Dedicated',
      'description': 'Play 100 games',
      'icon': '🎪',
    },
    AchievementType.firstFriend: {
      'title': 'Social',
      'description': 'Add your first friend',
      'icon': '👋',
    },
    AchievementType.tenFriends: {
      'title': 'Popular',
      'description': 'Add 10 friends',
      'icon': '👥',
    },
    AchievementType.perfectGame: {
      'title': 'Flawless',
      'description': 'Win without losing any pieces',
      'icon': '✨',
    },
  };
}
