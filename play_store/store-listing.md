# Play Store Listing — Sega 25

**Package:** `com.mohamedrajab.sega25`  
**Category:** Board → Strategy  
**Content rating:** Everyone (mild competitive play, no gambling, no chat abuse — but add “Users Interact” if you keep open rooms)  
**Tags:** strategy, board game, 5x5, custodial capture, offline, online multiplayer, ELO

## Title (30 chars)
`Sega 25 — Strategy Board Game`

## Short description (80 chars)
`5×5 custodial-capture strategy: local, vs AI (4 levels) & online. Friends & ELO.`

## Full description

Sega 25 is a fast, pure-strategy board game on a 5×5 board (center blocked).

**How to play**
• Placement: place 2 pieces per turn (center forbidden) until 12 each.
• Movement: move 1 piece orthogonally to an empty neighbor.
• Capture: sandwich an enemy between two of yours in a straight line — captured pieces are removed. Must continue capturing with the same piece if possible.
• Win by eliminating the opponent or having more pieces when no moves remain. Draw on tie.

**Modes**
• Local 2P on one device
• vs AI — Easy/Medium/Hard/Expert (minimax, center control)
• Online — create/join by Game ID, real-time Firestore sync, friend challenges

**Progression**
• Cloud accounts (Firebase Auth), ELO rating (starts 1200), match history, 19 achievements, Global + Friends leaderboards.

**Polish**
• English + Arabic, dark theme, optional sound effects, offline guest mode.

Built with Flutter & Firebase. No ads. Privacy-friendly.

## What's new (1.0.0)
Initial Play release: online rooms, friends, leaderboards, achievements, EN/AR.

## Feature graphic (1024×500) + Icon (512×512)
- Icon: reuse `assets/25.png` but export clean 512×512 PNG (no transparency, centered). Generate adaptive icon via `flutter_launcher_icons`.
- Feature graphic: dark `#0F1724`, centered 25 logo, tagline “5×5 Strategy — Capture by Sandwiching”.

## Screenshots (need 4+)
Capture: Main Menu, Board (placement), Board (capture), Online Lobby, Leaderboard, Friends, Profile — phone 16:9 and 7" tablet.
Place in `play_store/screenshots/` and upload in Play Console → Main store listing.

## Contact / Policy
- Contact: elzaimmohamed@gmail.com
- Privacy policy URL: host `PRIVACY_POLICY.md` (e.g., GitHub Pages) and paste in Console → Policy.
