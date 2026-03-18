import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/friend_request.dart';
import '../models/user.dart';
import '../services/friend_service.dart';
import '../services/user_service.dart';
import '../providers/account_provider.dart';

/// Friends screen with tabs for friend list, requests, and search
class FriendsScreen extends StatefulWidget {
  const FriendsScreen({super.key});

  @override
  State<FriendsScreen> createState() => _FriendsScreenState();
}

class _FriendsScreenState extends State<FriendsScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final FriendService _friendService = FriendService();
  final UserService _userService = UserService();
  final TextEditingController _searchController = TextEditingController();
  List<CloudUser> _searchResults = [];
  bool _searching = false;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _searchUsers(String query) async {
    if (query.isEmpty) {
      setState(() => _searchResults = []);
      return;
    }

    setState(() => _searching = true);
    try {
      final results = await _userService.searchUsers(query, limit: 20);
      final userId = context.read<AccountProvider>().userId;

      // Filter out current user
      setState(() {
        _searchResults = results.where((u) => u.userId != userId).toList();
      });
    } catch (e) {
      debugPrint('Search error: $e');
    } finally {
      setState(() => _searching = false);
    }
  }

  Future<void> _sendFriendRequest(CloudUser user) async {
    final accountProvider = context.read<AccountProvider>();
    final userId = accountProvider.userId;
    final userName = accountProvider.cloudUser?.displayName ?? 'Unknown';
    final userPhoto = accountProvider.cloudUser?.photoURL;

    if (userId == null) return;

    try {
      await _friendService.sendFriendRequest(
        fromUserId: userId,
        toUserId: user.userId,
        fromUserName: userName,
        fromUserPhoto: userPhoto,
      );

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Friend request sent to ${user.displayName}')),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: ${e.toString()}')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Friends'),
        bottom: TabBar(
          controller: _tabController,
          tabs: const [
            Tab(icon: Icon(Icons.people), text: 'Friends'),
            Tab(icon: Icon(Icons.notifications), text: 'Requests'),
            Tab(icon: Icon(Icons.search), text: 'Search'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          _buildFriendsList(),
          _buildRequestsList(),
          _buildSearchTab(),
        ],
      ),
    );
  }

  Widget _buildFriendsList() {
    final userId = context.watch<AccountProvider>().userId;
    if (userId == null) {
      return const Center(child: Text('Please sign in to view friends'));
    }

    return StreamBuilder<List<Friend>>(
      stream: _friendService.getFriendsStream(userId),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }

        if (snapshot.hasError) {
          return Center(child: Text('Error: ${snapshot.error}'));
        }

        final friends = snapshot.data ?? [];

        if (friends.isEmpty) {
          return const Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.people_outline, size: 80, color: Colors.grey),
                SizedBox(height: 16),
                Text('No friends yet'),
                Text('Search for players to add friends!'),
              ],
            ),
          );
        }

        return ListView.builder(
          itemCount: friends.length,
          itemBuilder: (context, index) {
            final friend = friends[index];
            return ListTile(
              leading: CircleAvatar(
                backgroundImage: friend.friendPhoto != null
                    ? NetworkImage(friend.friendPhoto!)
                    : null,
                child: friend.friendPhoto == null
                    ? Text(friend.friendName[0].toUpperCase())
                    : null,
              ),
              title: Text(friend.friendName),
              subtitle: Row(
                children: [
                  Icon(
                    friend.isOnline ? Icons.circle : Icons.circle_outlined,
                    size: 12,
                    color: friend.isOnline ? Colors.green : Colors.grey,
                  ),
                  const SizedBox(width: 4),
                  Text('Rating: ${friend.friendRating}'),
                ],
              ),
              trailing: PopupMenuButton(
                itemBuilder: (context) => [
                  const PopupMenuItem(
                      value: 'challenge', child: Text('Challenge')),
                  const PopupMenuItem(
                      value: 'remove', child: Text('Remove Friend')),
                ],
                onSelected: (value) async {
                  if (value == 'remove') {
                    await _friendService.removeFriend(
                        userId, friend.friendUserId);
                  } else if (value == 'challenge') {
                    // TODO: Implement direct challenge
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                          content: Text('Challenge feature coming soon!')),
                    );
                  }
                },
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildRequestsList() {
    final userId = context.watch<AccountProvider>().userId;
    if (userId == null) {
      return const Center(child: Text('Please sign in to view requests'));
    }

    return StreamBuilder<List<FriendRequest>>(
      stream: _friendService.getPendingRequestsStream(userId),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }

        if (snapshot.hasError) {
          return Center(child: Text('Error: ${snapshot.error}'));
        }

        final requests = snapshot.data ?? [];

        if (requests.isEmpty) {
          return const Center(child: Text('No pending requests'));
        }

        return ListView.builder(
          itemCount: requests.length,
          itemBuilder: (context, index) {
            final request = requests[index];
            return ListTile(
              leading: CircleAvatar(
                backgroundImage: request.fromUserPhoto != null
                    ? NetworkImage(request.fromUserPhoto!)
                    : null,
                child: request.fromUserPhoto == null
                    ? Text(request.fromUserName[0].toUpperCase())
                    : null,
              ),
              title: Text(request.fromUserName),
              subtitle: Text('Sent ${_formatTime(request.createdAt)}'),
              trailing: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  IconButton(
                    icon: const Icon(Icons.check, color: Colors.green),
                    onPressed: () async {
                      final accountProvider = context.read<AccountProvider>();
                      final cloudUser = accountProvider.cloudUser;

                      if (cloudUser != null) {
                        await _friendService.acceptFriendRequest(
                          requestId: request.requestId,
                          userId: userId,
                          friendUserId: request.fromUserId,
                          userName: cloudUser.displayName,
                          friendName: request.fromUserName,
                          userPhoto: cloudUser.photoURL,
                          friendPhoto: request.fromUserPhoto,
                          userRating: cloudUser.rating,
                        );
                      }
                    },
                  ),
                  IconButton(
                    icon: const Icon(Icons.close, color: Colors.red),
                    onPressed: () async {
                      await _friendService.rejectFriendRequest(
                        userId,
                        request.requestId,
                      );
                    },
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildSearchTab() {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(16.0),
          child: TextField(
            controller: _searchController,
            decoration: InputDecoration(
              hintText: 'Search players...',
              prefixIcon: const Icon(Icons.search),
              suffixIcon: _searching
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : null,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(30),
              ),
            ),
            onChanged: (value) => _searchUsers(value),
          ),
        ),
        Expanded(
          child: _searchResults.isEmpty
              ? const Center(child: Text('Search for players by name'))
              : ListView.builder(
                  itemCount: _searchResults.length,
                  itemBuilder: (context, index) {
                    final user = _searchResults[index];
                    return ListTile(
                      leading: CircleAvatar(
                        backgroundImage: user.photoURL != null
                            ? NetworkImage(user.photoURL!)
                            : null,
                        child: user.photoURL == null
                            ? Text(user.displayName[0].toUpperCase())
                            : null,
                      ),
                      title: Text(user.displayName),
                      subtitle: Row(
                        children: [
                          Icon(
                            user.isOnline
                                ? Icons.circle
                                : Icons.circle_outlined,
                            size: 12,
                            color: user.isOnline ? Colors.green : Colors.grey,
                          ),
                          const SizedBox(width: 4),
                          Text('Rating: ${user.rating}'),
                          const SizedBox(width: 8),
                          Text('${user.wins}W ${user.losses}L'),
                        ],
                      ),
                      trailing: ElevatedButton.icon(
                        icon: const Icon(Icons.person_add, size: 16),
                        label: const Text('Add'),
                        onPressed: () => _sendFriendRequest(user),
                      ),
                    );
                  },
                ),
        ),
      ],
    );
  }

  String _formatTime(DateTime time) {
    final diff = DateTime.now().difference(time);
    if (diff.inDays > 0) return '${diff.inDays}d ago';
    if (diff.inHours > 0) return '${diff.inHours}h ago';
    if (diff.inMinutes > 0) return '${diff.inMinutes}m ago';
    return 'just now';
  }
}
