# Music Player App — Flutter

<p align="center"><strong>A Flutter music-player assignment demonstrating audio playback integration.</strong></p>

## Table of Contents
- [Overview](#overview)
- [Application Layout](#application-layout)
- [Technology Stack](#technology-stack)
- [Requirements](#requirements)
- [Getting Started](#getting-started)
- [Run the Application](#run-the-application)
- [Audio Assets](#audio-assets)
- [Playback Behavior to Verify](#playback-behavior-to-verify)
- [Quality Checks](#quality-checks)
- [Copyright and Attribution](#copyright-and-attribution)
- [Potential Improvements](#potential-improvements)
- [License](#license)

## Overview
This is the application-level documentation for the Flutter music-player project stored in the `music_player/` directory of the parent repository.

The package uses Flutter and Dart and declares `audioplayers` for audio playback. The exact tracks, supported formats, controls, and playback lifecycle are defined by the source code and configured assets.

## Application Layout
The parent repository contains the nested Flutter package:
```text
Music_Player_App/
└── music_player/
    ├── lib/             # Flutter application source
    ├── assets/          # Audio and visual assets, if configured
    ├── pubspec.yaml     # Dependencies and asset declarations
    └── README.md
```

All Flutter commands in this document should be run from the `music_player/` directory.

## Technology Stack
- Flutter
- Dart
- `audioplayers` package
- Material UI

## Requirements
- Flutter SDK compatible with the nested package's SDK constraints.
- Android Studio or VS Code with Flutter and Dart extensions.
- Android emulator or supported physical device.
- Audio files that you own or have permission to distribute.

Verify Flutter:
```bash
flutter doctor
```

## Getting Started
Clone the parent repository:
```bash
git clone https://github.com/nurul-00/Music_Player_App.git
cd Music_Player_App/music_player
```

Install dependencies:
```bash
flutter pub get
```

## Run the Application
```bash
flutter run
```

To choose a target:
```bash
flutter devices
flutter run -d <device-id>
```

## Audio Assets
Review `pubspec.yaml` to see which asset directories are bundled. Review the player implementation to find the audio source passed to `audioplayers`.

When adding audio:
- Keep file paths consistent with the declared asset paths.
- Use formats supported by the selected platform and plugin version.
- Test missing-file and playback-error behavior.
- Avoid bundling large audio files unnecessarily.
- Use only music and sound files that you own or are licensed to distribute.

## Playback Behavior to Verify
When reviewing or extending the app, check:
1. How the selected track is represented.
2. How playback is started and stopped.
3. Whether pause and resume are supported.
4. How the UI responds when a track completes.
5. How playback errors are shown.
6. Whether the audio player is disposed correctly when the screen is removed.

Do not advertise a control as implemented unless it is connected to the audio player in the current source.

## Quality Checks
Run static analysis:
```bash
flutter analyze
```

Run tests:
```bash
flutter test
```

## Copyright and Attribution
The parent repository description references a Spotify-style design. This is an independent educational project, not an official Spotify application or service. Do not use Spotify branding in a way that suggests affiliation. Do not distribute copyrighted music without permission.

## Potential Improvements
- Add a track model and playlist data source.
- Add playback progress and seek controls.
- Add previous/next track behavior if playlists are supported.
- Handle audio focus and interruptions.
- Add clear empty and error states.
- Add widget tests for player controls.
- Add screenshots of the current running application.

## License
No explicit open-source license is currently specified. Unless a license is added, the source remains subject to the repository owner's rights. Contact the owner before reuse or redistribution.
