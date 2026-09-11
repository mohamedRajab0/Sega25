# Privacy Policy — Sega 25

**Last updated:** 2026-03-18  
**Package:** `com.mohamedrajab.sega25`  
**Contact:** `elzaimmohamed@gmail.com`

## Summary
Sega 25 is a 5×5 strategy board game with local, vs-AI, and online modes. We collect only what is needed to provide accounts, friends, leaderboards, and match history. No ads, no third-party ad SDKs.

## Data Collected
- **Account:** email, display name, optional avatar (image_picker + Firebase Storage). Passwords are hashed (SHA-256) and managed via Firebase Auth; we never store plaintext.
- **Gameplay:** rating (ELO, starts 1200), win/loss/draw, AI difficulty breakdown, match records (ratings before/after, mode, moves, duration, final board) in `matches/{id}`.
- **Social:** friends, friend requests (`users/{uid}/friends`, `friendRequests`), online status.
- **Device:** `shared_preferences` + `flutter_secure_storage` for local session; `INTERNET` + `ACCESS_NETWORK_STATE` permissions.

## How We Use It
- Provide authentication, cloud sync, friend discovery/challenges, leaderboards, achievements.
- Offline fallback creates a local guest profile when cloud is unavailable.

## Sharing
- Firebase (Google) as data processor: Auth, Firestore, Storage in project `sega-25` (`sega-25.firebasestorage.app`). No sale of data.
- No ad networks, no analytics SDKs (unless you add Firebase Analytics later — update this policy if so).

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
