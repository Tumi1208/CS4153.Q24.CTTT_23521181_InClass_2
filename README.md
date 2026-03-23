# Flappy Đức Phú

A lightweight Flutter class lab project with Flappy Bird style gameplay and personal branding for Đức Phú.

## Features

- Tap to jump
- Gravity-based movement
- Moving pipe obstacles
- Collision detection with pipes and ground
- Score and best score tracking
- Start screen and game over screen
- Personalized title and player portrait asset

## Project Structure

- `lib/main.dart`: app shell and editable personal information
- `lib/game/flappy_game_page.dart`: gameplay loop and UI
- `lib/game/models/pipe_pair.dart`: simple obstacle model
- `assets/images/duc_phu_portrait.jpg`: replace this file with the real Lab 01 profile image

## Run Steps

If you want to use the local Flutter SDK bundled in this project:

```bash
cd lab_flappy_x
./.flutter_sdk/bin/flutter pub get
./.flutter_sdk/bin/flutter run
```

If Flutter is already available on your system `PATH`, you can use:

```bash
flutter pub get
flutter run
```

## Personalization

- Asset path used by the player sprite: `assets/images/duc_phu_portrait.jpg`
- Change the displayed name and profile text in `lib/main.dart`
- Replace the placeholder image file with your real portrait from Lab 01
