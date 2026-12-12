# Google Play release checklist — Eghtanem 1.0.0

Everything in the repo is ready (signed build, icons, privacy policy, listing text, graphics).
The steps below happen in your accounts and must be done by you.

## 1. Back up the upload key (do this first)

The upload key was generated locally and is **not in git**:

- `android/keystore/release.jks`
- `android/key.properties` (contains the keystore password)

Copy both files to a safe place (password manager / encrypted drive). If they are lost, every future update is blocked until Google resets the upload key.

Upload certificate fingerprints (public, safe to share):

- SHA-1: `A2:60:F7:66:07:68:AA:6C:79:5D:B1:82:4C:52:16:63:A4:C6:EA:FD`
- SHA-256: `ED:A4:8E:A1:DB:18:20:68:14:AF:FA:6E:FE:25:15:84:C9:61:0E:8E:1E:86:BA:5E:A9:57:A6:B4:40:6E:A9:08`

## 2. Publish the privacy policy

1. Merge the PR into `main`.
2. GitHub → repo **Settings → Pages** → Source: *Deploy from a branch* → Branch `main`, folder `/docs` → Save.
3. After a minute the policy is live at
   `https://mahmoudasal.github.io/Eghtanem_App/privacy-policy.html`
   (the repo must be public for free GitHub Pages).

## 3. Build the release bundle

```bash
flutter build appbundle --release --dart-define=ENV=production
```

Output: `build/app/outputs/bundle/release/app-release.aab`.
For every later upload, bump `version:` in `pubspec.yaml` (the number after `+` must increase).

## 4. Create the app in Play Console

- App name: `Eghtanem - اغتنم` · Default language: Arabic · App · Free
- Package name: `com.eghtanem.quran` (`com.eghtanem.app` is taken on Google Play; the package name can never change after the app is created)
- Accept **Play App Signing** (Google holds the app signing key; you keep the upload key above).

## 5. App content (Policy → App content)

| Section | Answer |
|---|---|
| Privacy policy | URL from step 2 |
| Ads | **No**, the app contains no ads |
| App access | **All functionality is available without special access** (no login) |
| Content rating | Category *Reference, News, or Educational*; answer **No** to violence, sexuality, language, controlled substances, gambling, user interaction/sharing, location sharing, digital purchases. Expected: Everyone / PEGI 3 |
| Target audience | Recommended **13+ only** (13–15, 16–17, 18+). Including under-13 ages enrols the app in the Families policy, which needs extra review |
| Data safety | **Does your app collect or share any required user data types? → No.** All data (favourites, onboarding flag, cached reciter list) stays on the device. Data is encrypted in transit (HTTPS). No account, so no deletion flow is needed |
| News app / Health / Financial features / Government app | No |

## 6. Testing track requirement (personal accounts)

Personal developer accounts created after Nov 13, 2023 must run a **closed test with at least 12 testers opted in for 14 continuous days** before they can apply for production access.

1. Testing → Closed testing → create a track, upload the `.aab`, add testers (email list or Google Group).
2. Share the opt-in link; keep ≥ 12 testers opted in for 14 days.
3. Then Dashboard → **Apply for production**.

(Organisation accounts can go straight to production.)

## 7. Store listing

Paste the texts from `docs/play-store/listing.md` and upload the files in `docs/play-store/graphics/`.

## 8. Before you press "Send for review"

- [ ] Pre-launch report (runs automatically on uploaded builds) shows no crashes
- [ ] Release notes added (in `listing.md`)
- [ ] Countries/regions selected
- [ ] All *App content* sections show green ticks

## Known notes

- **16 KB page size:** the app's native libraries are 16 KB-aligned (Play's requirement for Android 15+). On Android 16+ devices, the Flutter engine library (`libflutter.so`) triggers a RELRO-alignment compatibility notice; that is fixed upstream in Flutter, not in this app, and does not block publishing.
- **Content sources:** Quran text, tafseer meanings and hadith ship inside the app; recitations stream from mp3quran.net; Seerah/Stories link to YouTube. Make sure you are comfortable with each source's terms of use.
- **iOS:** not part of this release.
