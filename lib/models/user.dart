import 'package:cloud_firestore/cloud_firestore.dart';

/// Cloud user model for Firestore storage
/// Represents a user's profile and game statistics
class CloudUser {
  final String userId;
  final String displayName;
  final String email;
  final String? photoURL;
  final int rating;
  final int bestRating;
  final int totalGames;
  final int wins;
  final int losses;
  final int draws;
  final int aiGames;
  final int localGames;
  final int onlineGames;
  final DateTime createdAt;
  final DateTime lastActive;
  final bool isOnline;
  final String? currentGameId;

  // AI difficulty stats
  final int aiEasyWins;
  final int aiEasyLosses;
  final int aiMediumWins;
  final int aiMediumLosses;
  final int aiHardWins;
  final int aiHardLosses;
  final int aiExpertWins;
  final int aiExpertLosses;

  CloudUser({
    required this.userId,
    required this.displayName,
    required this.email,
    this.photoURL,
    this.rating = 1200,
    this.bestRating = 1200,
    this.totalGames = 0,
    this.wins = 0,
    this.losses = 0,
    this.draws = 0,
    this.aiGames = 0,
    this.localGames = 0,
    this.onlineGames = 0,
    DateTime? createdAt,
    DateTime? lastActive,
    this.isOnline = false,
    this.currentGameId,
    this.aiEasyWins = 0,
    this.aiEasyLosses = 0,
    this.aiMediumWins = 0,
    this.aiMediumLosses = 0,
    this.aiHardWins = 0,
    this.aiHardLosses = 0,
    this.aiExpertWins = 0,
    this.aiExpertLosses = 0,
  })  : createdAt = createdAt ?? DateTime.now(),
        lastActive = lastActive ?? DateTime.now();

  /// Create from Firestore document
  factory CloudUser.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return CloudUser(
      userId: doc.id,
      displayName: data['displayName'] ?? '',
      email: data['email'] ?? '',
      photoURL: data['photoURL'],
      rating: data['rating'] ?? 1200,
      bestRating: data['bestRating'] ?? 1200,
      totalGames: data['totalGames'] ?? 0,
      wins: data['wins'] ?? 0,
      losses: data['losses'] ?? 0,
      draws: data['draws'] ?? 0,
      aiGames: data['aiGames'] ?? 0,
      localGames: data['localGames'] ?? 0,
      onlineGames: data['onlineGames'] ?? 0,
      createdAt: (data['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
      lastActive:
          (data['lastActive'] as Timestamp?)?.toDate() ?? DateTime.now(),
      isOnline: data['isOnline'] ?? false,
      currentGameId: data['currentGameId'],
      aiEasyWins: data['aiEasyWins'] ?? 0,
      aiEasyLosses: data['aiEasyLosses'] ?? 0,
      aiMediumWins: data['aiMediumWins'] ?? 0,
      aiMediumLosses: data['aiMediumLosses'] ?? 0,
      aiHardWins: data['aiHardWins'] ?? 0,
      aiHardLosses: data['aiHardLosses'] ?? 0,
      aiExpertWins: data['aiExpertWins'] ?? 0,
      aiExpertLosses: data['aiExpertLosses'] ?? 0,
    );
  }

  /// Convert to Firestore map
  Map<String, dynamic> toFirestore() {
    return {
      'displayName': displayName,
      'email': email,
      'photoURL': photoURL,
      'rating': rating,
      'bestRating': bestRating,
      'totalGames': totalGames,
      'wins': wins,
      'losses': losses,
      'draws': draws,
      'aiGames': aiGames,
      'localGames': localGames,
      'onlineGames': onlineGames,
      'createdAt': Timestamp.fromDate(createdAt),
      'lastActive': Timestamp.fromDate(lastActive),
      'isOnline': isOnline,
      'currentGameId': currentGameId,
      'aiEasyWins': aiEasyWins,
      'aiEasyLosses': aiEasyLosses,
      'aiMediumWins': aiMediumWins,
      'aiMediumLosses': aiMediumLosses,
      'aiHardWins': aiHardWins,
      'aiHardLosses': aiHardLosses,
      'aiExpertWins': aiExpertWins,
      'aiExpertLosses': aiExpertLosses,
    };
  }

  /// Create a copy with updated fields
  CloudUser copyWith({
    String? displayName,
    String? email,
    String? photoURL,
    int? rating,
    int? bestRating,
    int? totalGames,
    int? wins,
    int? losses,
    int? draws,
    int? aiGames,
    int? localGames,
    int? onlineGames,
    DateTime? createdAt,
    DateTime? lastActive,
    bool? isOnline,
    String? currentGameId,
    int? aiEasyWins,
    int? aiEasyLosses,
    int? aiMediumWins,
    int? aiMediumLosses,
    int? aiHardWins,
    int? aiHardLosses,
    int? aiExpertWins,
    int? aiExpertLosses,
  }) {
    return CloudUser(
      userId: userId,
      displayName: displayName ?? this.displayName,
      email: email ?? this.email,
      photoURL: photoURL ?? this.photoURL,
      rating: rating ?? this.rating,
      bestRating: bestRating ?? this.bestRating,
      totalGames: totalGames ?? this.totalGames,
      wins: wins ?? this.wins,
      losses: losses ?? this.losses,
      draws: draws ?? this.draws,
      aiGames: aiGames ?? this.aiGames,
      localGames: localGames ?? this.localGames,
      onlineGames: onlineGames ?? this.onlineGames,
      createdAt: createdAt ?? this.createdAt,
      lastActive: lastActive ?? this.lastActive,
      isOnline: isOnline ?? this.isOnline,
      currentGameId: currentGameId ?? this.currentGameId,
      aiEasyWins: aiEasyWins ?? this.aiEasyWins,
      aiEasyLosses: aiEasyLosses ?? this.aiEasyLosses,
      aiMediumWins: aiMediumWins ?? this.aiMediumWins,
      aiMediumLosses: aiMediumLosses ?? this.aiMediumLosses,
      aiHardWins: aiHardWins ?? this.aiHardWins,
      aiHardLosses: aiHardLosses ?? this.aiHardLosses,
      aiExpertWins: aiExpertWins ?? this.aiExpertWins,
      aiExpertLosses: aiExpertLosses ?? this.aiExpertLosses,
    );
  }

  /// Get win rate percentage
  double get winRate {
    if (totalGames == 0) return 0.0;
    return (wins / totalGames) * 100;
  }

  /// Get online games win rate
  double get onlineWinRate {
    if (onlineGames == 0) return 0.0;
    final onlineWins = totalGames > 0 ? wins : 0; // Simplified for now
    return (onlineWins / onlineGames) * 100;
  }
}
