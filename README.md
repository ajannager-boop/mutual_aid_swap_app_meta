# Elver — Lend a hand, nearby

> Bir el de sen ver · Steek een handje toe, in de buurt · Hilf mit, gleich in der Nähe

Elver is a mutual-aid app: neighbours publish help **requests** and
**offers**, chat with several interested people, select up to a
listing's capacity, meet, and rate completed help. Android-first
Flutter app with a PWA build from the same codebase, backed by
Firebase (Auth + Firestore + Hosting) on the free Spark plan.

Live PWA: https://paylas-yardimlasma.web.app ·
Privacy: https://paylas-yardimlasma.web.app/privacy.html

## Features

- **Listings**: requests and offers, 12 categories + 66 sub-skills,
  capacity 1–20 (group activities), optional event date/time, weekly
  auto-republish for offers/groups, one optional photo (compressed
  on-device, EXIF stripped), expiry with one-tap republish
- **Selection flow**: express interest with a short intro, owner chats
  with several people, selects up to capacity; others waitlist,
  withdraw anytime, spot-opened notifications
- **Chat**: 1:1 and group chat, unread badges + last-message previews,
  on-device translation (ML Kit on Android, Chrome Translator on PWA)
  with one-tap original
- **Discovery**: search, category filters, radius + nearest sorting,
  favorites, skill/request match labels, OpenStreetMap map with
  approximate pins (exact location is never stored or shown)
- **Trust & safety**: public profiles with ratings/reviews, verified
  badge, report (incl. photo reports) / block enforced in Firestore
  rules, moderation queue with ban/unban, rate limits, account
  deletion in-app
- **Notifications**: in-app notification centre; Android local
  reminders for expiry/events (no push/FCM — that needs Blaze)
- **4 languages**: English, Turkish, Dutch, German (UI + demo content)
- **Demo mode**: full app with seeded multilingual content, no account

## Architecture

```
lib/
├── main.dart                 # Firebase/App Check init, theme, ProviderScope
├── core/
│   ├── models/               # Request, Application, Message, Rating, Notification
│   ├── repositories/         # Firestore + demo implementations behind interfaces
│   ├── demo/demo_store.dart  # Local persistent demo data + seeds
│   ├── taxonomy.dart         # 12 categories, 66 sub-skills (coded, localized)
│   ├── connections_logic.dart# Unread/preview, capacity, recurring decisions
│   └── theme/                # Deep pine / teal / amber design tokens
├── l10n/                     # ARB files EN/TR/NL/DE + generated localizations
└── ui/
    ├── screens/              # home, detail, form, chat, group chat, connections,
    │                         # profile, public profile, settings, moderation…
    └── widgets/              # BrandMark logo, request card, empty state, map…
```

Security lives in `firestore.rules` (party-scoped chat, owner-only
favorites/read-state/private contact, block enforcement, capacity
cap, admin-only moderation). Setup and current Firebase state:
[docs/FIREBASE_SETUP.md](docs/FIREBASE_SETUP.md).

## Develop

```powershell
flutter pub get          # also regenerates l10n from ARB files
flutter analyze
flutter test             # unit + widget tests
flutter build web --release
# Android debug (emulator), from android/:
.\gradlew.bat :app:assembleDebug -Ptarget-platform=android-x64
```

Icons are generated, not hand-edited: `python3 tool/gen_elver_icons.py`
(launcher, adaptive foreground/monochrome, PWA, favicon; geometry
mirrors `BrandMark` in `lib/ui/widgets/app_logo.dart`).

Live rule checks against the real backend live in `scripts/`
(`e2e_two_account.py`, `e2e_account_deletion.py`); they create
temporary accounts and clean up after themselves.

## Status / parked

In closed development; not yet on Google Play. Parked until reopened:
push notifications and Firebase Storage (both need Blaze billing),
iOS build (code stays iOS-compatible), release signing/store listing.

## License

MIT
