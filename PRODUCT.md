# Product

<!-- impeccable:product-schema 1 -->

## Platform

adaptive

## Users

Everyday Arabic-speaking Muslims who open Eghtanem as a daily habit: reading or listening to the Quran, saying the morning and evening azkar with a counter, and reading a short hadith, story or reminder. Sessions are short and repeated, often one-handed, and often at fixed moments of the day (after prayer, morning, evening, before sleep).

## Product Purpose

Eghtanem (اغتنم, "seize the moment") brings the core daily Islamic resources into one calm, free app: the Quran (mushaf text plus recitation from several reciters), tafseer, hadith, azkar with a counter, stories of the prophets, and the Prophet's biography (seerah). Success means people come back every day because it is the quickest, most respectful way to keep up their daily worship and learning.

## Positioning

One free app with no accounts, no ads and no tracking that holds the daily essentials together and keeps working offline, instead of a set of single-purpose apps or a monetized super-app.

## Operating Context

- Used in short daily moments, frequently after prayer or at morning and evening azkar times.
- Quran audio streams from mp3quran.net reciters (the reciter list is cached for offline use). Seerah and prophets' stories link to YouTube lessons.
- Everything else (Quran text, tafseer/meanings, hadith, azkar) ships as local JSON and must work without internet.

## Capabilities and Constraints

- Flutter app; ships on Android and iOS, and each platform should feel native to it (Material on Android, Cupertino conventions on iOS) while keeping the same brand.
- Arabic-only interface, right-to-left throughout. English localization is not a goal.
- Offline-first: Quran, tafseer, hadith and azkar must work with no connection; only recitation audio and the linked lessons use the network.
- No login, no accounts, no ads, no tracking. (Authentication and Firebase were removed; the README still describes auth and is stale.)
- Features: Quran (surah list, reading page, reciter audio), Tafseer, Hadith, Azkar counter, Prophets' stories, Prophetic biography, first-run onboarding. Home is the category grid.
- Removed (2026-12-11): the short-video feed, with its sample likes and comments. Do not reintroduce invented social counts or attributed comments.
- Undecided: bookmarks/favorites and search, which the README lists but which are not confirmed in the current code.

## Brand Commitments

- Name: اغتنم (Eghtanem). Keep the existing logo (`assets/logo.png`, `assets/logo2.png`).
- Keep the brown/gold brand colour `#94795B` alongside near-black `#1D1D1B`.
- Fonts in use: Almarai for interface text, Hafs (KFGQPC HafsSmart) for Quran text.
- Tone is respectful and calm; sacred text is never decorated or truncated carelessly.

## Evidence on Hand

- Quran text and metadata: `assets/quran_metadata/quran.json`; meanings: `ar_ma3any.json`; hadith: `ibn_maja.json`; azkar: `adhkar.json`.
- Category artwork: `assets/cards_photos/` (Quran, hadith, azkar, seerah, aqeedah, Islamic manners).
- Onboarding art: `assets/onboarding/`. Icons: `assets/icons/`. App screenshots: `assets/screenshots/`.
- No user counts, ratings, testimonials or press exist; do not invent them.

## Product Principles

1. Daily habit first: the most frequent actions (continue reading, today's azkar) are the fewest taps away.
2. Sacred content leads: Quran and hadith text get the best typography, space and legibility; chrome recedes.
3. Works anywhere: every text feature works offline; network features degrade gracefully with clear Arabic messages.
4. Respectful and free: no accounts, ads, streaks-for-engagement or dark patterns.
5. Native on each platform: follow Android and iOS conventions rather than one platform imitating the other.

## Accessibility & Inclusion

- Full RTL correctness across every screen, including navigation, icons that imply direction, and text alignment.
- Respect system text scaling and keep Quran text comfortably large; maintain readable contrast on the brown/gold palette.
