# School Information System (Flutter + Firebase)

A cross-platform school information system built with Flutter and Firebase. The app supports three roles — **Admin**, **Teacher (Guru)**, and **Student (Siswa)** — providing dashboards tailored to each role for managing schedules, grades, announcements, and user accounts. A neon/cyber UI theme, charting with `fl_chart`, PDF/export utilities, and local notifications round out the experience.

## Core Features
- **Role-based dashboards**: Admin, Teacher, and Student flows routed via `AuthWrapper` with Provider state management.
- **User & profile management**: Admin can create/update/delete students and teachers, including account registration tied to Firebase Auth + Firestore.
- **Schedules**: CRUD for class schedules; teachers see their own, students see by class.
- **Grades & analytics**: Input grades per subject, compute final scores, and show semester-average charts using `fl_chart`.
- **Announcements**: Create and broadcast announcements with Firebase as the data layer.
- **PDF & printing**: Export/preview via `pdf` and `printing` packages (e.g., reports).
- **Notifications**: Local notifications support via `flutter_local_notifications`.

## Tech Stack
- **Framework**: Flutter (Dart 3.9.x)
- **Backend**: Firebase (Auth, Firestore, Firebase Core)
- **State Management**: `provider`
- **UI/Utilities**: `google_fonts`, `fl_chart`, `intl`, `shared_preferences`
- **Build Tools**: Flutter CLI

## Project Structure (high level)
```
lib/
  main.dart                 # App bootstrap, Firebase init, AuthWrapper routing
  providers/                # AuthProvider, DataProvider, SettingsProvider
  services/                 # FirestoreService, AuthService, NotificationService
  models/                   # Siswa, Guru, Jadwal, Nilai, Pengumuman
  screens/
    auth/                   # Login
    admin/                  # Admin dashboard, user/siswa/guru CRUD, schedules, announcements
    guru/                   # Teacher dashboard & grade input
    siswa/                  # Student dashboard, reports, charts
  utils/                    # Themes, shared styling
assets/                     # Icons, images (ensure added in pubspec.yaml)
```

## Firebase Setup
1. Create a Firebase project and enable **Authentication** (Email/Password) and **Cloud Firestore**.
2. Download configuration files:
   - `google-services.json` → `android/app/`
   - `GoogleService-Info.plist` → `ios/Runner/`
   - Optionally configure `firebase_options.dart` via `flutterfire configure` (already referenced in `main.dart`).
3. Ensure Firestore rules match your security needs for the roles (admin/teacher/student).

## Local Development
1. **Install dependencies**
   ```bash
   flutter pub get
   ```
2. **Run the app**
   ```bash
   flutter run
   ```
   Use the desired device/emulator; the app is configured for mobile platforms.
3. **Analyze & test**
   ```bash
   flutter analyze
   flutter test
   ```

## Environments & Configuration
- **Dart/Flutter SDK**: Dart ^3.9.2 (see `pubspec.yaml`), Flutter 3.x.
- **App icons**: Generated via `flutter_launcher_icons` (configured in `pubspec.yaml`).
- **Notifications**: Initialize via `NotificationService().init()` in `main.dart`; platform-specific permissions may be required.

## Data Model Highlights
- **Siswa**: `nis`, `nama`, `kelas`, `jurusan`
- **Guru**: `nip`, `nama`, `mataPelajaran`
- **Nilai**: semester, tugas/uts/uas, final score, and grade letter
- **Jadwal**: `hari`, `jam`, `kelas`, `mataPelajaran`, `guruId`, `namaGuru`
- **Pengumuman**: announcement content with timestamp

## How Routing & Roles Work
- `AuthWrapper` in `main.dart` checks auth state from `AuthProvider` and routes to the correct dashboard:
  - `AdminDashboardScreen`
  - `GuruDashboard`
  - `SiswaDashboard`
- Auth is handled via Firebase Auth; Firestore stores user role metadata and linked profile IDs.

## Useful Commands
- Format & lint: `flutter analyze`
- Run tests: `flutter test`
- Run app: `flutter run -d <device>`
- Regenerate launcher icons (if assets change): `flutter pub run flutter_launcher_icons:main`

## Contributing / Workflow
- Follow Flutter best practices and keep widgets/components small and reusable.
- Prefer `provider` for state, avoid holding BuildContext across async gaps.
- Keep UI responsive: use `LayoutBuilder`, `MediaQuery`, and existing responsive patterns in screens.

## License
This project is currently private (publish_to: none). Add a license file before distribution.
