import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/user.dart';
import '../models/friend_request.dart';
import '../services/leaderboard_service.dart';
import '../services/friend_service.dart';
import '../providers/account_provider.dart';

/// Leaderboard screen showing global and friends rankings
class LeaderboardScreen extends StatefulWidget {
  const LeaderboardScreen({super.key});

  @override
  State<LeaderboardScreen> createState() => _LeaderboardScreenState();
}

class _LeaderboardScreenState extends State<LeaderboardScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final LeaderboardService _leaderboardService = LeaderboardService();
  final FriendService _friendService = FriendService();

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Leaderboard'),
        bottom: TabBar(
          controller: _tabController,
          tabs: const [
            Tab(icon: Icon(Icons.public), text: 'Global'),
            Tab(icon: Icon(Icons.people), text: 'Friends'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          _buildGlobalLeaderboard(),
          _buildFriendsLeaderboard(),
        ],
      ),
    );
  }

  Widget _buildGlobalLeaderboard() {
    return StreamBuilder<List<CloudUser>>(
      stream: _leaderboardService.getGlobalLeaderboardStream(limit: 100),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }

        if (snapshot.hasError) {
          return Center(child: Text('Error: ${snapshot.error}'));
        }

        final users = snapshot.data ?? [];

        if (users.isEmpty) {
          return const Center(child: Text('No players yet'));
        }

        final currentUserId = context.watch<AccountProvider>().userId;

        return Column(
          children: [
            // Stats header
            FutureBuilder<Map<String, dynamic>>(
              future: _leaderboardService.getLeaderboardStats(),
              builder: (context, statsSnapshot) {
                final stats = statsSnapshot.data;
                if (stats == null) return const SizedBox.shrink();

                return Container(
                  padding: const EdgeInsets.all(16),
                  color: Theme.of(context).colorScheme.surfaceContainerHighest,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [
                      _StatItem(
                        label: 'Players',
                        value: '${stats['totalPlayers'] ?? 0}',
                      ),
                      _StatItem(
                        label: 'Avg Rating',
                        value: '${stats['averageRating'] ?? 0}',
                      ),
                      _StatItem(
                        label: 'Total Games',
                        value: '${stats['totalGames'] ?? 0}',
                      ),
                    ],
                  ),
                );
              },
            ),

            // Leaderboard list
            Expanded(
              child: ListView.builder(
                itemCount: users.length,
                itemBuilder: (context, index) {
                  final user = users[index];
                  final rank = index + 1;
                  final isCurrentUser = user.userId == currentUserId;

                  return Container(
                    color: isCurrentUser
                        ? Theme.of(context)
                            .colorScheme
                            .primaryContainer
                            .withOpacity(0.3)
                        : null,
                    child: ListTile(
                      leading: SizedBox(
                        width: 50,
                        child: Row(
                          children: [
                            Text(
                              '#$rank',
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: rank <= 3 ? 18 : 14,
                                color: rank == 1
                                    ? Colors.amber
                                    : rank == 2
                                        ? Colors.grey[400]
                                        : rank == 3
                                            ? Colors.brown
                                            : null,
                              ),
                            ),
                            if (rank <= 3)
                              Icon(
                                Icons.emoji_events,
                                color: rank == 1
                                    ? Colors.amber
                                    : rank == 2
                                        ? Colors.grey[400]
                                        : Colors.brown,
                                size: 20,
                              ),
                          ],
                        ),
                      ),
                      title: Row(
                        children: [
                          Text(
                            user.displayName,
                            style: TextStyle(
                              fontWeight:
                                  isCurrentUser ? FontWeight.bold : null,
                            ),
                          ),
                          if (isCurrentUser) ...[
                            const SizedBox(width: 4),
                            const Text(
                              '(You)',
                              style: TextStyle(
                                fontSize: 12,
                                fontStyle: FontStyle.italic,
                              ),
                            ),
                          ],
                        ],
                      ),
                      subtitle: Text(
                        '${user.wins}W ${user.losses}L ${user.draws}D • ${user.winRate.toStringAsFixed(1)}% win rate',
                      ),
                      trailing: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: Theme.of(context).colorScheme.primary,
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: Text(
                          '${user.rating}',
                          style: TextStyle(
                            color: Theme.of(context).colorScheme.onPrimary,
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                          ),
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildFriendsLeaderboard() {
    final userId = context.watch<AccountProvider>().userId;

    if (userId == null) {
      return const Center(
          child: Text('Please sign in to view friends leaderboard'));
    }

    return StreamBuilder<List<Friend>>(
      stream: _friendService.getFriendsStream(userId),
      builder: (context, friendsSnapshot) {
        if (friendsSnapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }

        final friends = friendsSnapshot.data ?? [];

        if (friends.isEmpty) {
          return const Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.people_outline, size: 80, color: Colors.grey),
                SizedBox(height: 16),
                Text('No friends yet'),
                Text('Add friends to see their rankings!'),
              ],
            ),
          );
        }

        final friendIds = friends.map((f) => f.friendUserId).toList();

        return FutureBuilder<List<CloudUser>>(
          future: _leaderboardService.getFriendsLeaderboard(
            userId: userId,
            friendIds: friendIds,
          ),
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(child: CircularProgressIndicator());
            }

            final rankedFriends = snapshot.data ?? [];

            return ListView.builder(
              itemCount: rankedFriends.length,
              itemBuilder: (context, index) {
                final user = rankedFriends[index];
                final rank = index + 1;

                return ListTile(
                  leading: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        '#$rank',
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(width: 8),
                      CircleAvatar(
                        backgroundImage: user.photoURL != null
                            ? NetworkImage(user.photoURL!)
                            : null,
                        child: user.photoURL == null
                            ? Text(user.displayName[0].toUpperCase())
                            : null,
                      ),
                    ],
                  ),
                  title: Text(user.displayName),
                  subtitle: Text(
                    '${user.wins}W ${user.losses}L ${user.draws}D',
                  ),
                  trailing: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: Theme.of(context).colorScheme.secondary,
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Text(
                      '${user.rating}',
                      style: TextStyle(
                        color: Theme.of(context).colorScheme.onSecondary,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                );
              },
            );
          },
        );
      },
    );
  }
}

class _StatItem extends StatelessWidget {
  final String label;
  final String value;

  const _StatItem({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(
          value,
          style: const TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
          ),
        ),
        Text(
          label,
          style: TextStyle(
            fontSize: 12,
            color: Theme.of(context).colorScheme.onSurfaceVariant,
          ),
        ),
      ],
    );
  }
}
