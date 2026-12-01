# TaskFlow

A team task manager for **Android, iOS and Web**, built with Flutter from one codebase.

> 🚧 Work in progress — built step by step. See the commit history.

## Planned features
- Sign in with email or Google
- Projects and tasks with status, priority and due date
- Real-time updates for the whole team
- Works offline and syncs later
- English and Arabic (right-to-left) support
- Light and dark mode

## Tech stack
Flutter · Dart · Riverpod · go_router · Supabase · Drift · GitHub Actions

## Run locally
The app signs in with [Supabase](https://supabase.com). Its URL and key are read at
build time and are never committed.

1. Copy `env.example.json` to `env.json` (git-ignored) and fill in the project URL and
   publishable key from Supabase > Project Settings > API.
2. Run:
```bash
flutter pub get
flutter run --dart-define-from-file=env.json
```

### Supabase setup
- **Email sign in** works out of the box (Auth > Providers > Email). With "Confirm email"
  on, new users get a confirmation link before they can sign in.
- **Google sign in**: create an OAuth client in Google Cloud (Web application), set its
  redirect URI to `https://<project-ref>.supabase.co/auth/v1/callback`, then paste the
  client ID and secret into Auth > Providers > Google.
- **Redirect URLs** (Auth > URL Configuration): add
  `com.dineshkatare.taskflow://login-callback` for Android and iOS, and your web
  address (for example `http://localhost:3000`) for web. For web, run with a fixed
  port: `flutter run -d chrome --web-port 3000 --dart-define-from-file=env.json`.

## Tests
```bash
flutter analyze
flutter test
```
