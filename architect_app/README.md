# The Architect

A gamified personal mastery app for Farzan — turn daily routines into an RPG.
Built with Flutter + Firebase (100% free on the Spark plan for a single user).

## What's inside

```
lib/
  main.dart                     # Entry point + auth gate
  firebase_options.dart         # PLACEHOLDER — regenerate with flutterfire configure
  models/
    user_model.dart             # users/{uid} — totalXp, level
    daily_log_model.dart        # users/{uid}/daily_logs/{YYYY-MM-DD}
    profile_model.dart          # users/{uid}/profiles/{id} + analyses/{date}
  services/
    auth_service.dart           # Firebase Auth wrapper
    firestore_service.dart      # All Firestore reads/writes
    xp_service.dart             # XP rules engine (single source of truth)
    ai_briefing_service.dart    # Calls Cloud Function -> Gemini for briefings
  screens/
    login_screen.dart           # Module: sign-in
    dashboard_screen.dart       # Module A: The Command Center
    battlefield_screen.dart     # Module B: The Battlefield (quests)
    workshop_screen.dart        # Module C: The Genius Workshop (mistake log)
    profile_builder_screen.dart # Module C: Profile Builder CRUD
  widgets/
    status_bar.dart             # Animated Mana/Strength/Influence bars
    quest_card.dart             # Quest row (counter or toggle style)
  utils/
    constants.dart              # Personas, enemies, side quests, levels, XP values

functions/
  index.js                      # Cloud Function: generateBriefing (Gemini proxy)
  package.json

firestore.rules                 # Locks all data to the single authenticated owner
firebase.json
firestore.indexes.json
pubspec.yaml
```

## ⚠️ One thing to fix before your first build: `gradle-wrapper.jar`

This project includes the full `android/` folder (Gradle config, manifest,
Kotlin `MainActivity`, app icons, `gradlew` scripts). Everything is here
**except one binary file**: `android/gradle/wrapper/gradle-wrapper.jar`.
It couldn't be generated in the offline environment this project was built
in, since it's a compiled Java binary, not source code.

You have three easy options — pick whichever is fastest for you:

**Option A — Codemagic (recommended, zero setup):**
Codemagic's Flutter build machines already have Gradle installed and will
regenerate this file automatically the first time the build runs. **You
don't need to do anything** — just push this project as-is and start a
build using the included `codemagic.yaml`.

**Option B — Building locally with Flutter installed:**
Run this once from the project root:
```bash
flutter create . --platforms=android
```
This safely re-runs Flutter's Android project scaffolding on top of the
existing files and will restore the missing wrapper jar without touching
your `lib/` code.

**Option C — Manual:**
Download `gradle-wrapper.jar` for Gradle 8.6 from the official Gradle
distribution and place it at `android/gradle/wrapper/gradle-wrapper.jar`.

## Note on Expo

This project is built with **Flutter**, not React Native — so it can't be
opened or built in **Expo** (Expo is a React Native–specific toolchain).
**Codemagic** works great for Flutter and is the recommended path above.
If you'd ever want an Expo/React Native version instead, that would require
rewriting the app in a different framework from scratch.

## One-time setup

### 1. Prerequisites
- Flutter SDK installed (`flutter --version` to confirm)
- Node.js 20 (for Cloud Functions)
- A free Google account for Firebase

### 2. Create the Firebase project
1. Go to https://console.firebase.google.com → **Add project** → give it a name
   (e.g. `the-architect-farzan`). You can decline Google Analytics — not needed.
2. Stay on the **Spark (free) plan**.

### 3. Enable the services you need
In the Firebase console for your new project:
- **Authentication** → Sign-in method → enable **Email/Password**.
  Then go to the **Users** tab → **Add user** → create Farzan's one account
  (email + password). This is the only account that will ever exist.
- **Firestore Database** → Create database → start in **production mode**
  (the rules file in this repo already locks it down correctly) → pick any
  region close to you.
- **Cloud Functions** requires the **Blaze (pay-as-you-go)** plan to deploy,
  *but* Blaze still has a generous free tier (2M invocations/month) so for a
  single user this will realistically cost **$0/month**. If you'd rather stay
  strictly on Spark, skip Cloud Functions — the app has a built-in fallback
  briefing that works with zero backend.

### 4. Connect the Flutter app to your Firebase project
```bash
dart pub global activate flutterfire_cli
npm install -g firebase-tools
firebase login
cd the_architect
flutterfire configure
```
Select your project, choose **android** (and **ios** if you want), and let it
overwrite `lib/firebase_options.dart` with your real keys.

### 5. Install Flutter dependencies
```bash
flutter pub get
```

### 6. (Optional) Deploy the AI briefing Cloud Function
```bash
firebase functions:secrets:set GEMINI_API_KEY
# paste your free key from https://aistudio.google.com/apikey
firebase deploy --only functions,firestore:rules
```
If you skip this step, just deploy the rules:
```bash
firebase deploy --only firestore:rules
```
The Command Center's "Daily Mission Briefing" will automatically fall back to
a static-but-still-personalized message if the function isn't deployed.

### 7. Run the app
```bash
flutter run
```
Sign in with the email/password you created in step 3.

## Building on Codemagic (no computer needed)

1. Push this project to a GitHub/GitLab/Bitbucket repo.
2. Go to [codemagic.io](https://codemagic.io) → sign in → **Add application**
   → connect your repo. Codemagic will detect it's a Flutter project.
3. Before your first build, replace the placeholder
   `android/app/google-services.json` with your real one from the Firebase
   console (Project settings → Your apps → Android app), and commit it —
   or, if you'd rather not commit secrets to the repo, base64-encode it and
   store it as an encrypted environment variable named `GOOGLE_SERVICES_JSON`
   in Codemagic's **Environment variables** settings (the included
   `codemagic.yaml` already knows how to decode it).
4. Also replace `lib/firebase_options.dart` with the real file generated by
   `flutterfire configure` (run that once on any machine with Flutter
   installed, then commit the result) — this only needs to be done once.
5. Start a build using the **android-release** workflow from the included
   `codemagic.yaml`. It will produce an installable `.apk` (and `.aab` for
   Play Store) as a downloadable build artifact — no local Flutter install
   required on your end.
6. Download the `.apk` from the Codemagic build page onto your phone and
   install it directly (you may need to allow "install from unknown
   sources" once).

## Game design reference

| Action                          | XP     |
|----------------------------------|--------|
| Study Block (50 min)              | +10    |
| Red Zone (60 min, hardest task)   | +20    |
| Workout (45 min)                  | +15    |
| Side Quest                        | +5     |
| Mistake Analyzed                  | +5     |
| Unplanned phone use, per 30 min over budget (30 min free/day) | -5 |
| Regretful joke (self-reported)    | -10    |

**Levels:** Recruit (1) → Initiate → Apprentice Strategist → Observer →
Hunter (5) → Analyst → Silent Strategist → Architect → Mentalist →
Unbeatable Genius (10).

All of this is data-driven from `lib/utils/constants.dart` — tune goals,
XP values, personas, enemies, and side quests there without touching any
screen code.

## Notes & next steps
- The Firestore rules restrict all reads/writes to `request.auth.uid`
  matching the document owner, so even though this is a "single user" app,
  no one else could read Farzan's data even if they got the Firebase config.
- Cloud Functions cold-starts are usually invisible for a briefing call
  once/day; expect a spinner of a second or two.
- To add a home-screen widget, streak tracking, or push notification
  reminders later, `daily_logs` already has everything needed to compute
  streaks (just check consecutive `dateId`s with non-zero progress).
