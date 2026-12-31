# Product decisions

Decisions by Ercan, recorded so they are not re-litigated in code
reviews or feature batches. Newest first.

## 2026-12-27

- **Community ownership succession.** When a community owner
  deletes their account, ownership transfers to the
  longest-standing moderator, else the longest-standing member
  (memberIds order is join order); the successor and other
  members are notified, and the invite code, chat, announcements
  and pending join requests survive. Only when the owner was the
  sole member is the community deleted, with tagged listings
  detached first (public untagged, community-only closed).
  Archiving a living neighbourhood group because its founder
  left was rejected.
- **Expiry sweep without Blaze.** Any signed-in user whose client
  encounters an expired listing (feed, community page,
  saved-search check) flips it to `expired`; rules allow exactly
  that status-only transition after the stored expiry instant
  (`expiresAtTs`). The owner is notified once (pinned
  deterministic id), applicants end their own interest on next
  open and are notified once. Weekly-recurring listings are
  never swept by others. A listing nobody views stays open in
  storage but hidden by the client date filter.
- **Cursor pagination.** Home feed, community listings and
  connections load a live first page per sub-query and fetch
  older pages by Firestore cursor on scroll/show-more instead of
  one capped query (300/100/200) silently dropping older items.
  Filters/search/sorts run over loaded pages and auto-load more
  (bounded) when results are too few.
- **Unlimited-capacity offers.** An offer (e.g. lending a ladder)
  can be posted with unlimited capacity (`capacity: 0` sentinel,
  offers only, enforced in rules). Everyone interested can be
  chatted with one-to-one and selected — the 5-chat cap does not
  apply — the listing never fills and nobody is waitlisted.
  Completing one person does not close it. Rules cap participants
  at 500 accepted as a document-size guard.
- **Wording.** Turkish UI/docs no longer use the old offer verb
  (it connotes offering oneself); offers are "teklif etmek /
  paylaşmak / yardım teklifleri" ("Teklif edebilirim",
  "Tekliflerim", "Teklif eden").
- **Auto-republish wording.** The recurring toggle said "repeat
  weekly" while offers run 7/30/90 days. It now says "republish
  automatically when it expires" in all four languages; the
  period is the chosen listing duration (`repeatDays`), which is
  what the logic already did.

## 2026-12-26

- **Pilot communities are private by default.** Posting into a
  community defaults to community-only visibility (members, owner
  and moderators read it; public is an explicit choice). Communities
  join open or by approval; a regenerable invite code (leader-read
  only, never on the public community document) bypasses approval.
  Community chat is members-only with leader-pinned announcements.
- **Street-area location.** The place picker selects street,
  neighbourhood, district or city ("Street, City" labels, fuzzy
  apostrophe-insensitive search) and offers "Use my location"
  (detected street area, user confirms). House numbers are never
  stored or shown, coordinates snap to the ~500 m grid before any
  use, and the exact address is shared only in chat by choice.

- **No voice messages.** Chat stays text, photo and file. Do not add
  audio recording/playback or a microphone permission.
- **No manual backup/restore.** Data continuity across updates is
  guaranteed by schema guards and backward-compatible reads instead
  (see [DATA_CONTINUITY.md](DATA_CONTINUITY.md)); the JSON data export
  in Settings stays as a transparency feature, not a restore path.
- **No release preparation** (Play listing, AAB, store assets,
  signing) until Ercan explicitly reopens it. The landing page shows
  Android as "coming soon" with a configurable Play URL placeholder.
- **No waitlist ranks or position numbers.** Waitlisted people see
  that they are waitlisted and are notified if a spot opens; the app
  never shows "position 3" or any ordering of the waitlist.
- Listings may carry **up to 4 photos**; the first is the card cover.
- **Typing indicator + read receipts** in 1:1 and group chat, with a
  privacy toggle in Settings (turning it off is reciprocal: you
  neither send nor see them).
- **Saved searches** with in-app new-listing alerts, checked when
  the app opens (no push sender on the Spark plan).
- Group events can be added to a calendar via an **.ics** file.
- Growth basics: invite link + QR, optional referral source on
  signup, admin metrics in moderation, pilot invite templates
  ([PILOT_INVITES.md](PILOT_INVITES.md)).
- **First launch** asks for language (EN/TR/NL/DE) before onboarding,
  only on a fresh install; existing users are never forced.
- A static **landing/share page** (`/get`) is the target of share and
  invite links: Android coming-soon, web/PWA install, iOS
  Add-to-Home-Screen instructions.

## Earlier standing decisions

- Global, multilingual (EN/TR/NL/DE UI; other people's listings and
  messages translated on-device where supported, original toggle).
- Mobile-first: Android + PWA (iOS bridge), iOS native much later;
  keep libraries iOS-compatible, spend no iOS effort now.
- Approximate location only (street area at most, ~500 m grid, no
  house number); exact address only if the owner shares it in chat.
- Capacity/selection model: owner chats with up to 5 interested
  people, selects up to listing capacity, others waitlisted.
- Spark plan only: no Blaze, no paid push, no phone verification,
  App Check enforcement off until Ercan decides otherwise.
- Goal: community benefit + portfolio; money secondary.

## 2026-12-31 design direction D + events (Ercan approved)

- Visual identity direction D: warm cream `#FFF7E8`, deep forest
  green `#0B4F3A`, vivid orange `#F97316` (decorative; text uses
  `#C2410C` for AA), peach/sage tints, 20px cards, pill buttons,
  original painterly Dutch-neighbourhood illustration, photo-left
  listing cards, desktop left rail + right rail (neighbourhood
  pulse, categories, communities, saved searches).
- **Events are first-class** (supersedes the earlier removal of
  event dates): group activities may carry `eventStartsAt`, shown
  in the Events tab sorted by date with places left, join/interest
  through the existing selection logic, and add-to-calendar via
  .ics. Location stays approximate (area label only).
- **Neighbourhood-first location labelling:** reverse geocoding
  prefers buurt/neighbourhood, then quarter/wijk, then street,
  then stadsdeel — e.g. Grasrijk rather than the larger Strijp
  district. Coordinates remain snapped ~500 m, never a house
  number.
- Neighbourhood pulse digest (open listings, events in the next
  7 days, my communities) surfaces on Home, Events and the
  desktop right rail.
