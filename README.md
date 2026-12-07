# SEGA-25 — Strategy Board Game

> Flutter 3.4+ • Dart • Firebase • Provider • 5×5 custodial capture

A polished 5×5 strategy board game: **place → move → capture** by sandwiching. Built with Flutter for Android / iOS / Web / Desktop, with **local 2P**, **vs AI (4 levels)**, and **online multiplayer** via Firestore. Includes cloud accounts, friends, leaderboards (ELO), achievements, and full match history.

<p>
  <a href="https://play.google.com/store/apps/details?id=com.mohamedrajab.sega25"><img alt="Get it on Google Play" src="https://img.shields.io/badge/Google%20Play-com.mohamedrajab.sega25-41454A?logo=googleplay&logoColor=white"></a>
  <img alt="Flutter" src="https://img.shields.io/badge/Flutter-3.4+-02569B?logo=flutter&logoColor=white">
  <img alt="Dart" src="https://img.shields.io/badge/Dart-%5E3.4-0175C2?logo=dart&logoColor=white">
  <img alt="Firebase" src="https://img.shields.io/badge/Firebase-Auth%20%7C%20Firestore%20%7C%20Storage-FFCA28?logo=firebase&logoColor=black">
  <img alt="License" src="https://img.shields.io/badge/license-MIT-green">
  <img alt="Platforms" src="https://img.shields.io/badge/platforms-Android%20%7C%20iOS%20%7C%20Web%20%7C%20Linux%20%7C%20macOS%20%7C%20Windows-lightgrey">
</p>

---

## 🎮 Demo

**Live web / PWA:** https://sega25.web.app  
**Android download:** https://sega25.web.app/download

| Main Menu | Game Board | Online Lobby |
|---|---|---|
| <img src="assets/25.png" width="250" alt="Main Menu"> | *add `screenshots/board.png`* | *add `screenshots/lobby.png`* |

> Screenshots are thin right now — add 2–3 PNGs to `screenshots/` and they will render here automatically.

---

## ✨ Features

**Core Gameplay**
- 5×5 board, center cell blocked. 12 pieces per player.
- **Placement Phase:** place 2 pieces per turn (center forbidden).
- **Play Phase:** move orthogonally to adjacent empty cell.
- **Custodial capture:** enemy piece sandwiched between two of yours in a straight line is removed. Must continue capturing with same piece if possible.
- Win by eliminating opponent or having more pieces when no moves remain; tie = draw.

**Single Player AI**
- 4 difficulties: Easy / Medium / Hard / Expert (thinking 400–1800 ms)
- Heuristic + depth-limited minimax (depth 3→6), center control, capture preference.

**Multiplayer**
- **Local 2P** on one device
- **Online** via Firestore rooms: create/join by Game ID, real-time sync, friend challenges, `waiting|playing|finished` status

**Professional Platform (Firebase)**
- **Auth:** email/password, email verification, password recovery, re-auth
- **Cloud Profiles:** Firestore `users/{uid}`, rating (ELO, start 1200), win/loss/draw, AI breakdown, online presence, avatar via Firebase Storage
- **Friends:** search by name, send/accept/reject, block, 3 tabs (Friends | Requests | Search), `users/{uid}/friends|friendRequests`
- **Leaderboards:** Global Top 100, Friends ranking, Top winners / Most active / Best win rate, rating distribution
- **Match History:** `matches/{id}` with ratings before/after, mode, moves, duration, final state; pagination + head-to-head
- **Achievements:** 19 across Wins / AI / Streaks / Rating (1400–2000) / Activity / Social / Flawless — auto-unlock

**Polish**
- Bilingual EN/AR (`lib/l10n`), dark theme, `google_fonts` (Inter), sound effects (optional), local fallback via `SharedPreferences` + `flutter_secure_storage` when offline.

---

## 🧱 Tech Stack

| Layer | Choice |
|---|---|
| Framework | Flutter 3.4+ (Material 3, dark theme `#0F1724`) |
| Language | Dart `>=3.4.0 <4.0.0` |
| State | `provider ^6.1.2` |
| Backend | `firebase_core`, `firebase_auth`, `cloud_firestore`, `firebase_storage` |
| Local | `shared_preferences`, `flutter_secure_storage`, `crypto` (SHA-256) |
| Media | `audioplayers`, `image_picker`, `google_fonts`, `cupertino_icons` |
| L10n | `flutter_localizations` (EN/AR) |

---

## 📁 Project Structure

```
lib/
  main.dart                # Firebase init + MultiProvider (Locale/Game/Account)
  firebase_options.dart    # FlutterFire config (sega25-new)
  l10n/app_localizations.dart
  models/ {game_state, enums, user, player_account, match_record, cloud_match_record, achievement, friend_request}
  providers/ {game_provider, account_provider, locale_provider}
  services/ {auth, user, friend, leaderboard, match_history, achievement, online, ai, sound}
  screens/ {start, main_menu, game, online_lobby, auth_login/signup, login/signup, account, profile, stats, friends, leaderboard, instructions, home}
  widgets/ {board, piece, language_switcher}
  utils/ {avatar_provider}
assets/
  25.png
  sounds/                  # place.mp3, move.mp3, capture.mp3, turn.mp3, gameover.mp3, invalid.mp3 (optional)
test/
  widget_test.dart
```

Firestore:

```
users/{uid} {displayName,email,photoURL,rating,bestRating,totalGames,wins/losses/draws, aiGames..., isOnline, lastActive}
  friends/{friendId}
  friendRequests/{requestId} {fromUserId,toUserId,status,createdAt}
  achievements/{type}
matches/{matchId} {player1/2Id,Names,Photos,winner,mode,ratingsBefore/After,timestamp,totalMoves,duration,finalGameState}
rooms/{roomId} {state, status, host/guest {Id,Name,Photo,Rating}, players, type, invitedFriendId}
```

See `PROFESSIONAL_FEATURES.md` for full schema and service API.

---

## 🚀 Quick Start

```bash
# 1. Requirements: Flutter 3.4+, Dart 3.4+, Firebase CLI (optional)
flutter --version

# 2. Install
flutter pub get

# 3. Firebase (project: sega25-new)
#    Enable: Authentication (Email/Password), Firestore, Storage
#    Then apply rules below and create indexes.

# 4. Run
flutter run          # debug
flutter run -d chrome  # web
flutter build apk --release
```

**Firestore Rules** (`Firestore → Rules`):

```javascript
rules_version = '2';
service cloud.firestore {
  match /databases/{database}/documents {
    match /users/{userId} {
      allow read: if true;
      allow create: if request.auth != null && request.auth.uid == userId;
      allow update, delete: if request.auth != null && request.auth.uid == userId;
      match /{document=**} {
        allow read: if request.auth != null;
        allow write: if request.auth != null && request.auth.uid == userId;
      }
    }
    match /matches/{matchId} {
      allow read: if true;
      allow create: if request.auth != null;
    }
    match /rooms/{roomId} {
      allow read, write: if true;
    }
  }
}
```

**Storage Rules**:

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

## 🌐 Web / PWA (Live)

- **Live app:** https://sega25.web.app
- **Android download page:** https://sega25.web.app/download
- **Hosting project:** `sega25` (static web build only)
- **Backend project:** `sega25-new` (Auth + Firestore + Storage)
- **Deploy a new build:**

```bash
flutter build web --release
firebase deploy --only hosting --project sega25
firebase deploy --only firestore:rules,firestore:indexes --project sega25-new
```

**Install on phone (no store fees):**
- **Android (Chrome):** open the live URL → menu → **Install app** / **Add to Home screen**.
- **iOS (Safari):** open the live URL → Share → **Add to Home Screen**.

The PWA runs full-screen from the home screen. Publishing to Google Play / the App Store is optional and has separate developer fees.

**Required Composite Indexes** (Firestore → Indexes):

```
users: rating desc, totalGames asc
       isOnline asc, rating desc
matches: player1Id asc, timestamp desc
         player2Id asc, timestamp desc
rooms: status asc, createdAt desc
```

Add navigation to cloud features in `lib/screens/main_menu.dart`:

```dart
ElevatedButton.icon(
  icon: const Icon(Icons.people),
  label: const Text('Friends'),
  onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const FriendsScreen())),
);
ElevatedButton.icon(
  icon: const Icon(Icons.leaderboard),
  label: const Text('Leaderboard'),
  onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const LeaderboardScreen())),
);
```

Cloud sync is automatic: `AccountProvider` records results via `recordGameResult()` + achievement checks; offline falls back to `SharedPreferences` with a guest profile.

---

## 📈 Growth analytics

`events` is a write-only Firestore collection (`read: false`), inspected from
the Firebase Console. Every event carries an anonymous `installId` that lives
only on the device (`RetentionTracker`), so sessions can be joined without an
account.

| Event | When |
| --- | --- |
| `install` | First launch on a device (once per install). |
| `app_open` | First launch of each local day; includes `day` (days since install). |
| `retention_d1` / `retention_d7` | Opened again exactly on day 1 / day 7. |
| `play_now_tapped` | The primary CTA was used (`source`: start or menu). |
| `quick_match_started/joined/created/failed` | Quick match funnel. |

Every event also carries first-touch campaign fields (`acq_source`, `acq_medium`,
`acq_campaign`, `acq_ref`) captured from `utm_*` query parameters. Campaign
links and ready-to-post content live in [`marketing/`](marketing/).

`app_open` is deduplicated by a daily document id, so multiple launches in the
same day count once. Use the `day` index to rebuild the full retention curve.

## 🎯 Rating (ELO)

- Start 1200, K-factor: AI 40, Local 20, Online 32 — standard chess formula, shown on profile / friends / leaderboards.

## 🏆 Achievements (19)

Wins 1/10/50/100, AI Easy→Expert, Streaks 3/5/10, Rating 1400/1600/1800/2000, Activity 10/100 games, Social 1/10 friends, Flawless.

---

## 🧪 Testing & Quality

```bash
flutter analyze
flutter test
```

Current `test/widget_test.dart` asserts `Sega25App` builds (counter placeholder removed). Add game-logic unit tests under `test/` as needed.

Lint: `flutter_lints ^4.0.0` via `analysis_options.yaml` (`include: package:flutter_lints/flutter.yaml`).

---

## 📚 Docs

- `QUICK_START.md` — 5-minute Firebase + smoke tests
- `PROFESSIONAL_FEATURES.md` — services, schemas, usage snippets
- `IMPLEMENTATION_SUMMARY.md` — end-to-end feature checklist
- `INTEGRATION_GUIDE.md` — provider wiring + room API
- `SOUND_EFFECTS.md` — `assets/sounds/` spec (optional; app silently skips missing files)

---

## ♟️ SEGA-25 Rules (summary)

1. 5×5 board, center blocked.  
2. Placement: 2 pieces per turn, not center.  
3. After 24 placed, move 1 piece orthogonally per turn.  
4. Capture by sandwiching straight line; captured removed; must continue with same piece if another capture exists.  
5. Win = opponent has 0 pieces, or more pieces when no moves remain.

---

## 🤝 Contributing

PRs welcome. Please run `flutter analyze && flutter test` before submitting.

## 📄 License

MIT — see `LICENSE`.

## 👤 Author

**Mohamed Rajab** — [@mohamedRajab0](https://github.com/mohamedRajab0)

> If this helped you, please ⭐ the repo.
