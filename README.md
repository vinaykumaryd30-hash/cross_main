# CrossCheck — Flutter Mobile App (Standalone, No Backend)

This is a **native Flutter/Dart** rewrite of the CrossCheck React frontend —
**frontend only**. There is no Spring Boot code, and unlike the first version
of this app, **it does not call any backend or network API at all.**

All data (users, candidates, dashboard stats, notifications, audit logs) is
seeded locally in `lib/services/api_service.dart` and kept in memory for the
life of the app session. Every screen works fully offline — login, add/edit
candidates, verify, hire, upload documents, etc. — using that local data.

## Demo logins
- Admin: `admin@crosscheck.com` / `Admin@123`
- HR: `hr@crosscheck.com` / `Hr@123`
- Recruiter: `recruiter@crosscheck.com` / `Recruiter@123`

Or tap **Create Account** to register a new local user — it's stored in
memory too.

## What's included
- Landing, Login, Register, Forgot Password (all local — no network)
- Dashboard with charts computed from the local candidate data
- Candidates list with search + risk filter
- Add/Edit Candidate form (photo, offer letter, employment, education, identity)
- Candidate Details with tabs: Overview, Profile, Employment, Education, Identity, Offer, Documents, Activity
- Verifications, Reports (demo placeholder — see note below), Notifications, Audit Logs, Admin Panel, Profile
- Role-based navigation (Admin Panel only visible to ADMIN role)
- 5 pre-seeded demo candidates with realistic risk/verification data

## Setup (Android Studio)

1. **Install Flutter SDK** if you haven't: https://docs.flutter.dev/get-started/install
   Android Studio → Plugins → install the **Flutter** and **Dart** plugins.

2. **Unzip this project**, e.g. `crosscheck_flutter/`.

3. Open a terminal **inside that folder** and run (only needed once, to
   generate the native Android/iOS project files):
   ```
   flutter create . --project-name crosscheck_flutter --org com.crosscheck
   ```
   If it asks to overwrite anything, say **no** — it should only fill in
   what's missing (`android/`, `ios/`, etc.), not touch `lib/` or `pubspec.yaml`.

4. Install dependencies:
   ```
   flutter pub get
   ```

5. In Android Studio, open **Device Manager**, start any emulator (e.g.
   Pixel 9a), select it in the device dropdown at the top, then click the
   green ▶ **Run** button (or Shift+F10).

That's it — no backend to start, no URL to configure. The app is fully
self-contained.

## Where the "data layer" lives
Everything is in **`lib/services/api_service.dart`**. It exposes the exact
same method names the rest of the app expects (`login`, `candidates`,
`createCandidate`, `verify`, `hire`, `dashboard`, etc.) but implements them
against in-memory Dart lists instead of HTTP calls — so every screen in
`lib/screens/` works completely unmodified.

If you ever *do* want to connect a real backend later, this is the only
file you'd need to swap back to HTTP calls — nothing else in the app needs
to change.

## Known limitations of standalone mode
- **Data resets on app restart** — it's in-memory only (login session
  persists via `shared_preferences`, but candidates/users reset). If you
  want persistence across restarts, the candidate/user lists can be backed
  by `shared_preferences` or a local database like `sqflite` or `hive`.
- **PDF report download** is a placeholder — it confirms the candidate
  exists but doesn't generate a real PDF, since that was previously done
  server-side. Add a package like `pdf` if you want real PDF generation
  on-device.
- **Document uploads** are stored by filename/type only (not the actual
  file bytes), since there's no backend to persist them to.

## Architecture notes
- **State management:** `provider` (`AuthProvider`)
- **Routing:** `go_router`
- **Local "database":** in-memory Dart lists inside `ApiService`, seeded on
  first use
- **Auth/session persistence:** `shared_preferences`
- **Charts:** `fl_chart`
- **File/photo picking:** `image_picker` + `file_picker` (still local device
  access — no upload target, just read + convert to base64 for display)
