# Privacy Policy — Sega 25

**Last updated:** 2026-12-04  
**Package:** `com.mohamedrajab.sega25`  
**Contact:** `elzaimmohamed@gmail.com`

## Summary
Sega 25 is a 5×5 strategy board game with local, vs-AI, and online modes. We collect only what is needed to provide accounts, friends, leaderboards, match history, and in-match chat. No ads, no third-party ad SDKs.

## Data Collected
- **Account:** email, display name, optional avatar (image_picker + Firebase Storage). Passwords are hashed (SHA-256) and managed via Firebase Auth; we never store plaintext.
- **Gameplay:** rating (ELO, starts 1200), win/loss/draw, AI difficulty breakdown, match records (ratings before/after, mode, moves, duration, final board) in `matches/{id}`.
- **Social:** friends, friend requests (`users/{uid}/friends`, `friendRequests`), online status.
- **Chat:** messages sent inside an online room are stored in that room's document while the match exists. Guest names and message text are visible to the other player in the room. Do not share sensitive information in chat.
- **Invites:** room links contain only the six-character room code. The code is random, temporary, and needs no account to join.
- **Anonymous product events:** app opened, invite link opened, room created/joined, match completed, and share button used. Events contain no name, email, chat text, or precise location; they are used only to measure whether the invite flow works.
- **Device:** `shared_preferences` + `flutter_secure_storage` for local session; `INTERNET` + `ACCESS_NETWORK_STATE` permissions.

## How We Use It
- Provide authentication, cloud sync, friend discovery/challenges, leaderboards, achievements, and in-match chat.
- Measure the invite/onboarding funnel in aggregate so we can fix broken steps.
- Offline fallback creates a local guest profile when cloud is unavailable.

## Sharing
- Firebase (Google) as data processor: Auth, Firestore, Storage in project `sega25-new` (`sega25-new.firebasestorage.app`). No sale of data.
- No ad networks. No third-party analytics SDKs; product events are stored in our own Firestore `events` collection.

## Security
- Firebase Auth, Firestore Security Rules (per-user write), Storage rules (`profile_pictures/{uid}.jpg`). TLS in transit, encrypted at rest by Firebase.

## Retention & Deletion
- Delete your account in-app or email us; we delete `users/{uid}` and linked subcollections on request within 30 days.

## Children
- Not directed to children under 13. No age-gated collection beyond local `age` field used for display.

## Your Rights
- Access, correct, export, or delete your data via the app or by contacting us. EU/GDPR and similar rights respected.

## Changes
Posted here and in Play Console. Material changes notified in-app.

## Host This
Publish this file at your site (e.g., `https://mohamedRajab0.github.io/Sega25/privacy`) and paste that URL in **Play Console → Policy → Privacy Policy**.
