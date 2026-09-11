# Play Console — Data safety (fill verbatim)

**Package:** `com.mohamedrajab.sega25`  
**Encryption in transit:** Yes (Firebase TLS)  
**Data deletion:** Yes — user can request deletion via in-app or email `elzaimmohamed@gmail.com` (delete `users/{uid}` + subcollections). Declare “Yes, users can request that data be deleted”.

### Collects

| Data type | Collected? | Shared? | Purpose | Optional? |
|---|---|---|---|---|
| Email | Yes | No (Firebase processor only) | Account management | No |
| Name (displayName) | Yes | No | Account / leaderboard | No |
| Photos (avatar) | Yes — optional | No | Profile | Yes |
| App activity (match history, wins/losses, rating) | Yes | No | Gameplay / leaderboard | No |
| App interactions (friend requests, rooms) | Yes | No | Gameplay | No |
| Device IDs (Firebase Auth UID) | Yes | No | Account | No |

**No** location, financial, health, contacts, files beyond avatar.  
**No** third-party ad SDKs, no analytics by default.

> If you later add Firebase Analytics / Crashlytics, update this sheet + Privacy Policy and declare “Analytics” + “Crash logs”.

### Security practices
- Data encrypted in transit: Yes
- Data encrypted at rest by Firebase
