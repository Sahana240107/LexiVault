# LexiVault

> A little space for every word.

LexiVault is a personal vocabulary app for Android. Capture words, idioms, phrasal verbs and phrases as you find them, turn them into AI-written cards, and remember them with spaced repetition.

## Contents

- [Features](#features)
- [Tech stack](#tech-stack)
- [Architecture](#architecture)
- [Project structure](#project-structure)
- [Getting started](#getting-started)
- [Building the APK](#building-the-apk)
- [Database](#database)
- [Backend API](#backend-api)
- [How it works](#how-it-works)
- [Testing](#testing)
- [Troubleshooting](#troubleshooting)
- [Security and privacy](#security-and-privacy)
- [Limitations and roadmap](#limitations-and-roadmap)

## Features

### Accounts and profile
- Email sign-up with verification, Google sign-in (needs provider setup) and password reset
- Two-step optional onboarding: name, English level, interests, daily goal, reminder time and entry types
- Profile settings, password change and sign-out

### Capture
- Type a word, or a request such as “save bite the bullet”
- Voice capture using Android speech recognition
- Share selected text from other apps into LexiVault
- Optional context, usage and example sentence
- Save without AI when a card can't be generated

### AI word cards
- Meaning, simple explanation, usage, example, synonyms, antonyms and tags
- Automatic type detection and collection suggestion
- Preview, edit and regenerate before saving
- Duplicate warning
- Results matched to your level and interests

### Personal library
- Dictionary with search (including tags), type filters, favourites, recently added and due for review
- Sort by newest, oldest or A–Z
- Word cards with pronunciation; swipe left for the next word and right for the previous one
- Edit, favourite and delete entries
- Built-in and custom collections; long-press your own collection to rename or delete it

### Home and journal
- Time-based greeting and daily goal progress
- AI word of the day, with a full **Explore this word** page
- Today's words and words waiting for review
- Activity calendar with the words saved on each day

### Review
- Meaning recall, multiple choice, contextual usage, sentence construction and mixed review
- AI feedback on your sentences
- Spaced repetition with learning states: New, Learning, Familiar, Mastered
- Session summary and a **Needs attention** list with commonly confused words

### Growth
- Totals for collected, retained, learning and difficult words
- Weekly chart, streaks, six-week accuracy and breakdowns by type and collection
- Weekly recap for current and earlier weeks, with that week's words and a review of them

### Offline, reminders and backup
- Saved words are readable offline; changes and reviews sync later
- Daily review reminder and a weekly recap notification (Sunday, 18:00)
- Export words, collections and profile to a JSON file

## Tech stack

| Layer | Technology |
|---|---|
| Mobile app | Flutter (Dart), Android |
| Native features | Kotlin: speech, text-to-speech, sharing, export, notifications |
| Auth and database | Supabase (PostgreSQL with row level security) |
| Backend | Python, FastAPI, Uvicorn |
| AI | Groq API (`openai/gpt-oss-20b` by default) |
| Local storage | `shared_preferences` (cache and sync queue) |

Flutter packages: `flutter_svg`, `supabase_flutter`, `shared_preferences`, `http`.

## Architecture

```
Android app ──── auth and data ────▶ Supabase
     │
     └── AI requests + user token ──▶ FastAPI ──▶ Groq
                                         └── verifies token with Supabase
```

The app reads and writes data directly in Supabase. Only AI requests go through the backend, which keeps the Groq key off the phone.

## Project structure

```
lexivault/
├── android/            Android project and native Kotlin code
├── assets/             Fonts (with OFL licences) and watermark
├── backend/            FastAPI service
├── lib/
│   ├── app/            App entry, auth gate, navigation
│   ├── core/           Theme, shared widgets, configuration
│   ├── data/           Models, stores, sync, scheduling, statistics
│   └── features/       auth, capture, collections, dictionary, growth,
│                       home, journal, onboarding, profile, review
├── supabase/           SQL migrations (001–006)
├── test/               Unit and widget tests
└── env.example.json    App configuration template
```

## Getting started

### Requirements
- Flutter SDK (stable) and Android Studio with the Android SDK
- Java 17
- Python 3
- A Supabase project and a Groq API key

### 1. Database
In the Supabase SQL Editor, run the files in `supabase/` once each, in order from `001` to `006`.

### 2. Authentication
In Supabase:
- Add the redirect URL `com.lexivault.app.lexivault://login-callback`
- Keep email confirmation on and set the minimum password length to 8
- Optional: enable Google with a “Web application” OAuth client

Supabase's built-in email sender is limited and intended for testing. Configure your own SMTP provider before adding other users.

### 3. Backend
Copy `backend/.env.example` to `backend/.env`:

| Variable | Description |
|---|---|
| `GROQ_API_KEY` | Your Groq key |
| `GROQ_MODEL` | Model name |
| `SUPABASE_URL` | Project URL |
| `SUPABASE_PUBLISHABLE_KEY` | Publishable key |

```powershell
cd backend
python -m venv .venv
.venv\Scripts\python -m pip install -r requirements.txt
.venv\Scripts\python -m uvicorn main:app --port 8000
```

### 4. App
Copy `env.example.json` to `env.json`:

```json
{
  "SUPABASE_URL": "https://YOUR-PROJECT.supabase.co",
  "SUPABASE_PUBLISHABLE_KEY": "sb_publishable_YOUR_KEY",
  "API_URL": "https://your-backend.example.com"
}
```

Leave out `API_URL` to use `http://10.0.2.2:8000`, which reaches your PC from the emulator. Do not end the address with `/`.

```powershell
flutter pub get
flutter run --dart-define-from-file=env.json
```

### Android manifest
`android/app/src/main/AndroidManifest.xml` needs:
- Permissions: `INTERNET`, `POST_NOTIFICATIONS`, `RECEIVE_BOOT_COMPLETED`
- On `MainActivity`: the `login-callback` deep link, a `SEND` `text/plain` intent filter, and `flutter_deeplinking_enabled` set to `false`
- The `.Reminders` receiver for `BOOT_COMPLETED` and `MY_PACKAGE_REPLACED`
- A `queries` entry for `android.intent.action.TTS_SERVICE`

## Building the APK

```powershell
flutter build apk --release --dart-define-from-file=env.json
```

Output: `build/app/outputs/flutter-apk/app-release.apk`. Use `--debug` for a debug build (`app-debug.apk`). Configuration is compiled into the APK, so rebuild after changing `env.json`.

The default debug signing is fine for personal use. Publishing to a store needs your own signing key.

### Hosting the backend
Deploy `backend/` to any Python host (for example Render):
- Root directory: `backend`
- Build: `pip install -r requirements.txt`
- Start: `uvicorn main:app --host 0.0.0.0 --port $PORT`
- Set the four environment variables on the host

## Database

All tables use row level security, so each user can access only their own rows. Accounts live in Supabase's `auth.users`; deleting a user removes their data.

```
auth.users ─┬─ 1:1 ─ profiles
            ├─ 1:N ─ entries ─ 1:N ─ reviews
            ├─ 1:N ─ collections
            └─ 1:N ─ daily_words
```

### `profiles`
| Column | Type | Notes |
|---|---|---|
| `id` | uuid | Primary key, references `auth.users` |
| `display_name` | text | |
| `level` | text | Default `Beginner` |
| `interests` | text[] | |
| `daily_goal` | int | 1–50, default 6 |
| `reminder_time` | text | `HH:mm`, null when off |
| `entry_types` | text[] | |
| `onboarded` | boolean | |

### `entries`
| Column | Type | Notes |
|---|---|---|
| `id` | uuid | Primary key |
| `user_id` | uuid | Owner |
| `name` | text | 1–200 characters |
| `type` | text | `word`, `idiom`, `phrasal`, `phrase` |
| `meaning`, `simple`, `usage` | text | |
| `example`, `context`, `tags` | text | |
| `synonyms`, `antonyms` | text[] | |
| `category` | text | Collection name |
| `favorite` | boolean | |
| `step` | int | Schedule position, 0–6 |
| `due`, `last_reviewed` | date | |
| `misses` | int | Forgotten count |
| `confused_with` | text | |
| `created_at` | timestamptz | |

### `collections`
Custom collections only; built-in ones are defined in the app.

| Column | Type | Notes |
|---|---|---|
| `id` | uuid | Primary key |
| `user_id` | uuid | Owner |
| `name` | text | 1–40 characters, unique per user |

### `reviews`
| Column | Type | Notes |
|---|---|---|
| `id` | bigint | Primary key |
| `user_id` | uuid | Owner |
| `entry_id` | uuid | References `entries`, cascades on delete |
| `mode` | text | `recall`, `choice`, `context`, `sentence` |
| `rating` | text | `forgot`, `hard`, `good`, `easy` |
| `client_id` | uuid | Unique, prevents duplicate syncs |
| `created_at` | timestamptz | |

### `daily_words`
| Column | Type | Notes |
|---|---|---|
| `user_id`, `day` | uuid, date | Composite primary key |
| `word` | text | Used to avoid repeats |
| `details` | jsonb | Full word card |

## Backend API

Every request needs `Authorization: Bearer <Supabase access token>`. Interactive documentation is at `/docs`.

| Endpoint | Purpose | Main input |
|---|---|---|
| `POST /cards` | Generate a word card | `text`, `context`, `collections` |
| `POST /daily-word` | Generate the word of the day | `used` |
| `POST /check-sentence` | Check a sentence | `word`, `meaning`, `sentence` |

`/cards` and `/daily-word` also accept `level` and `interests`.

Errors: `401` sign-in invalid, `422` invalid input, `429` AI limit reached, `502` AI failure.

## How it works

### Spaced repetition
Words move through days 0, 1, 3, 7, 14, 21 and 30.

| Rating | Effect |
|---|---|
| Forgot | Returns to Day 1 |
| Hard | Repeats the current gap (at least one day) |
| Good | Moves forward one step |
| Easy | Moves forward two steps |

Automatically marked modes count a correct answer as Good and a wrong one as Forgot. Practising words that aren't due doesn't change their schedule.

### Offline sync
Changes to entries, collections and reviews are applied on the phone first and queued. The queue is sent when the app can reach Supabase. If two devices change the same field, the last to sync wins.

AI features, profile changes and a new word of the day need an internet connection.

## Testing

```powershell
flutter analyze
flutter test
```

Tests cover tab navigation and the capture sheet, word model defaults, review scheduling, weekly statistics, streaks and accuracy. There are no automated tests for the backend, sync or native Android code.

## Troubleshooting

| Problem | Fix |
|---|---|
| AI request returns `404` with `//cards` in the log | Remove the trailing `/` from `API_URL` and rebuild |
| AI works on the emulator but not on the phone | Set `API_URL` to the hosted HTTPS address |
| First AI request is slow | Free hosting may be waking up |
| Keyboard doesn't appear in the emulator | Turn on the on-screen keyboard under Physical keyboard settings |
| “Application Control policy has blocked this file” | Windows is blocking unsigned build tools; build with `--debug` |
| Sign-in email doesn't arrive | Check Supabase email limits or configure SMTP |

## Security and privacy

- Never commit `env.json`, `backend/.env` or signing keys.
- Only the Supabase **publishable** key belongs in the app. Never use the secret key there.
- The Groq key stays on the backend.
- Captured text, context and practice sentences are sent to Groq; level and interests are included when making cards and the daily word.
- For a personal deployment, turn off new sign-ups after creating your account.

## Limitations and roadmap

- Android only
- Backups can be exported but not restored
- No profile photo or in-app account deletion
- No home screen widget
- Notifications may arrive a few minutes late

Planned ideas: restore from backup and a word-of-the-day widget.