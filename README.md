# Eghtanem

Flutter app for daily Islamic content: Quran recitation, Tafseer, Hadith, Dhikr tracking, and a short-video feed. Personal project.

![Flutter](https://img.shields.io/badge/Flutter-Dart%20%E2%89%A53.3-blue)

## Features

- **Quran:** read and listen to recitations from multiple reciters
- **Tafseer:** read Quran interpretation, stored locally
- **Hadith:** browse hadiths and save the ones you like
- **Dhikr:** daily remembrances with a counter
- **Video feed:** short videos that play when visible and pause when scrolled off screen, so off-screen videos use no playback resources

## 📱 Screenshots

<table>
  <tr>
    <td><img src="assets/screenshots/1.png" width="200" alt="Onboarding Screen"></td>
    <td><img src="assets/screenshots/2.png" width="200" alt="Quran Screen"></td>
    <td><img src="assets/screenshots/3.png" width="200" alt="Hadith Screen"></td>
  </tr>
  <tr>
    <td><img src="assets/screenshots/4.png" width="200" alt="Dhikr Screen"></td>
    <td><img src="assets/screenshots/5.png" width="200" alt="Videos Screen"></td>
    <td><img src="assets/screenshots/6.png" width="200" alt="Tafseer Screen"></td>
  </tr>
  <tr>
    <td><img src="assets/screenshots/7.png" width="200" alt="Dhikr Screen"></td>
    <td><img src="assets/screenshots/8.png" width="200" alt="Videos Screen"></td>
    <td><img src="assets/screenshots/9.png" width="200" alt="Tafseer Screen"></td>
  </tr>
  <tr>
    <td><img src="assets/screenshots/10.png" width="200" alt="Dhikr Screen"></td>
    <td><img src="assets/screenshots/11.png" width="200" alt="Videos Screen"></td>
    <td><img src="assets/screenshots/12.png" width="200" alt="Tafseer Screen"></td>
    
  </tr>
</table>

## Architecture

Feature-first Clean Architecture with BLoC (Cubit) for state and GetIt for dependency injection.

```
lib/
├── core/          # config, constants, theme, utilities
├── features/
│   ├── categories/
│   ├── dhikr/
│   ├── hadith/
│   ├── home/
│   ├── quran/
│   ├── tafseer/
│   └── video/
├── models/
├── views/
├── widgets/
├── app_router.dart
└── injection.dart
```

## Stack

Flutter · Dart · flutter_bloc · get_it · dio · equatable · json_serializable · video_player · visibility_detector · audioplayers · shared_preferences

## Run it

```bash
git clone https://github.com/mahmoudasal/Eghtanem_App.git
cd Eghtanem_App
flutter pub get
dart run build_runner build --delete-conflicting-outputs
flutter run
```

Videos come from `assets/data/videos.json`. Edit that file to change the feed.

## What I'd do next

- Add bloc tests for the Quran, Dhikr, and video cubits (`bloc_test` and `mocktail` are already set up)
- Add a GitHub Actions workflow that runs `flutter analyze` and `flutter test`
