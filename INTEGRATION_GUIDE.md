# Integration Guide - Professional Features

## Quick Start Integration

### Step 1: Update main.dart

Add the new services to your providers:

```dart
import 'package:provider/provider.dart';
import 'providers/account_provider.dart';
import 'providers/game_provider.dart';
import 'providers/locale_provider.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  
  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => LocaleProvider()),
        ChangeNotifierProvider(create: (_) => GameProvider()),
        ChangeNotifierProvider(create: (_) => AccountProvider()), // Already includes cloud features
      ],
      child: const MyApp(),
    ),
  );
}
```

### Step 2: Add Navigation to New Screens

In your main menu or app drawer, add:

```dart
// Navigate to Friends
ElevatedButton(
  onPressed: () {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const FriendsScreen()),
    );
  },
  child: const Text('Friends'),
),

// Navigate to Leaderboard
ElevatedButton(
  onPressed: () {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const LeaderboardScreen()),
    );
  },
  child: const Text('Leaderboard'),
),
```

### Step 3: Update Login/Signup Screens

Your existing login/signup screens will automatically use cloud authentication if an email is provided.

**For Signup:**
```dart
final accountProvider = Provider.of<AccountProvider>(context, listen: false);

// This now creates a cloud account automatically
await accountProvider.signUp(
  nameController.text,
  emailController.text,
  int.parse(ageController.text),
  passwordController.text,
  profilePath: _imagePath,
);
```

**For Login:**
```dart
// If email format, uses cloud login
await accountProvider.login(
  emailOrNameController.text, // Can be email or username
  passwordController.text,
);
```

### Step 4: Update Online Game Flow

When creating an online game, pass user info:

```dart
final accountProvider = Provider.of<AccountProvider>(context, listen: false);
final onlineService = OnlineService();

final roomId = await onlineService.createRoom(
  gameState,
  hostId: accountProvider.userId,
  hostName: accountProvider.cloudUser?.displayName,
  hostPhoto: accountProvider.cloudUser?.photoURL,
  hostRating: accountProvider.cloudUser?.rating,
);
```

### Step 5: Record Games with Cloud Sync

After a game ends, the AccountProvider automatically syncs to cloud:

```dart
// Existing code - no changes needed!
await accountProvider.recordGameResult(
  mode: GameMode.online,
  humanWon: playerWon,
  draw: isDraw,
);

// For online games, also save cloud match:
if (accountProvider.useCloudSync && opponentId != null) {
  await accountProvider.saveCloudMatch(
    opponentId: opponentId,
    opponentName: opponentName,
    opponentPhoto: opponentPhoto,
    winner: playerWon ? 'player1' : (isDraw ? 'draw' : 'player2'),
    mode: 'online',
    player1RatingBefore: ratingBefore,
    player2RatingBefore: opponentRatingBefore,
    player1RatingAfter: ratingAfter,
    player2RatingAfter: opponentRatingAfter,
    totalMoves: moveCount,
    gameDuration: gameDuration,
  );
}
```

### Step 6: Check Achievements After Games

```dart
import 'package:sega25_game/services/achievement_service.dart';

final achievementService = AchievementService();

// After recording game result
if (accountProvider.cloudUser != null) {
  final newAchievements = await achievementService.checkAndUnlockAchievements(
    userId: accountProvider.userId!,
    user: accountProvider.cloudUser!,
    currentWinStreak: calculateWinStreak(), // Implement this
    lastGameWon: playerWon,
    lastGameMode: 'online',
  );

  // Show achievement notifications
  for (var achievementType in newAchievements) {
    final achievement = Achievement.fromType(achievementType, unlockedAt: DateTime.now());
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('🎉 Achievement Unlocked: ${achievement.icon} ${achievement.title}'),
        backgroundColor: Colors.green,
      ),
    );
  }
}
```

### Step 7: Add Friends Button to Online Menu

```dart
// In online_menu_screen.dart or similar
AppBar(
  title: const Text('Online'),
  actions: [
    IconButton(
      icon: const Icon(Icons.people),
      onPressed: () {
        Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const FriendsScreen()),
        );
      },
    ),
    IconButton(
      icon: const Icon(Icons.leaderboard),
      onPressed: () {
        Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const LeaderboardScreen()),
        );
      },
    ),
  ],
),
```

### Step 8: Show Online Status

Update user's online status:

```dart
// On app start/login
if (accountProvider.userId != null) {
  await UserService().setOnlineStatus(accountProvider.userId!, true);
}

// On app close/logout
if (accountProvider.userId != null) {
  await UserService().setOnlineStatus(accountProvider.userId!, false);
}
```

### Step 9: Friend Challenges

Add option to challenge friends directly:

```dart
// In friends list
onTap: () async {
  final onlineService = OnlineService();
  final accountProvider = Provider.of<AccountProvider>(context, listen: false);
  
  final roomId = await onlineService.createFriendChallenge(
    hostId: accountProvider.userId!,
    hostName: accountProvider.cloudUser!.displayName,
    friendId: friend.friendUserId,
    hostPhoto: accountProvider.cloudUser?.photoURL,
    hostRating: accountProvider.cloudUser?.rating,
  );
  
  // Show dialog with room code or navigate to game
  showDialog(
    context: context,
    builder: (context) => AlertDialog(
      title: const Text('Challenge Sent'),
      content: Text('Room code: $roomId\nShare this with your friend!'),
    ),
  );
}
```

## Firebase Security Rules

Add these to Firestore Security Rules:

```javascript
rules_version = '2';
service cloud.firestore {
  match /databases/{database}/documents {
    
    // Users collection
    match /users/{userId} {
      allow read: if true; // Public profiles
      allow create: if request.auth != null && request.auth.uid == userId;
      allow update: if request.auth != null && request.auth.uid == userId;
      allow delete: if request.auth != null && request.auth.uid == userId;
      
      // Friends subcollection
      match /friends/{friendId} {
        allow read: if request.auth != null && request.auth.uid == userId;
        allow write: if request.auth != null && request.auth.uid == userId;
      }
      
      // Friend requests subcollection
      match /friendRequests/{requestId} {
        allow read: if request.auth != null && request.auth.uid == userId;
        allow create: if request.auth != null;
        allow update: if request.auth != null && request.auth.uid == userId;
      }
      
      // Achievements subcollection
      match /achievements/{achievementId} {
        allow read: if true;
        allow write: if request.auth != null && request.auth.uid == userId;
      }
    }
    
    // Matches collection
    match /matches/{matchId} {
      allow read: if true;
      allow create: if request.auth != null;
      allow update: if false; // Matches are immutable
      allow delete: if false;
    }
    
    // Rooms collection
    match /rooms/{roomId} {
      allow read: if true;
      allow create: if true; // Allow anonymous room creation
      allow update: if true; // Allow game state updates
      allow delete: if request.auth != null;
    }
  }
}
```

## Firebase Storage Rules

```javascript
rules_version = '2';
service firebase.storage {
  match /b/{bucket}/o {
    match /profile_pictures/{userId}.jpg {
      allow read: if true;
      allow write: if request.auth != null && request.auth.uid == userId;
    }
  }
}
```

## Testing Workflow

1. **Create Test Accounts:**
   - Sign up 2-3 test accounts
   - Verify emails received
   
2. **Test Friend System:**
   - Search for users
   - Send friend requests
   - Accept/reject requests
   - View friends list
   
3. **Test Online Games:**
   - Create room with account A
   - Join with account B
   - Play game
   - Verify match recorded
   
4. **Test Leaderboards:**
   - Play multiple games
   - Check global ranking
   - Check friends ranking
   
5. **Test Achievements:**
   - Win first game
   - Beat AI at different difficulties
   - Reach rating milestones

## Troubleshooting

### "User not found" after signup
- Check Firebase Console > Authentication
- Verify email verification sent
- User created even if email not verified

### Leaderboard empty
- Ensure users have played games
- Check Firestore rules allow reads
- Verify rating field exists in user documents

### Friend requests not appearing
- Check Firestore security rules
- Verify subcollection path correct
- Check for errors in console

### Match history not saving
- Ensure both players have userId
- Check matches collection permissions
- Verify CloudMatchRecord data complete

## Performance Tips

1. **Limit Leaderboard Size:** Default 100 is good
2. **Paginate Match History:** Load 20-50 at a time
3. **Cache Friend List:** Use StreamBuilder efficiently
4. **Debounce Search:** Wait 500ms before searching users
5. **Offline Mode:** App works without cloud, syncs when online

## Next Steps

After integration:
1. Test all features thoroughly
2. Add loading indicators for cloud operations
3. Handle network errors gracefully
4. Add retry logic for failed operations
5. Implement proper logout flow
6. Add settings for cloud sync toggle

Your game now has professional-grade account management, social features, and game tracking! 🎮
