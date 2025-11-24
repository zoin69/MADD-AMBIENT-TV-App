# RelaxLoop (tvOS) - Prototype

A simple tvOS application that plays beautiful looping ambient scenes (ocean waves, fireplace, city at night, forest rain) for relaxation, background ambiance, and mood setting.

## Concept Development
- **Purpose**: Provide a zero-friction way to transform any room’s atmosphere using curated, looping ambient visuals and subtle audio.
- **Principles**:
  - Instant start, minimal UI
  - Focus-first navigation and large-screen typography (tvOS HIG)
  - Smooth animations and high performance
- **Core Features**:
  - Home grid of ambient scenes
  - Full-screen looping video with subtle audio
  - Minimal overlay (Back, Play/Pause)
  - Optional mood-based playlists (data included; basic UI can be extended)

## Competitive Analysis
- **Calm for TV**: Strong brand, wide content library; heavier onboarding and broader meditation features. RelaxLoop focuses narrowly on ambient scenes with simpler UX.
- **NatureVision TV**: Good nature loops; curation can feel generic. RelaxLoop emphasizes modern aesthetic and mood-based playlists.
- **Apple TV Screensavers**: Gorgeous loops but not user-controlled. RelaxLoop gives intentional selection, quick switching, and simple controls.

## Value of Ambient TV Experiences
- Enhances environment for relaxation, deep work, hosting, or sleep preparation.
- Reduces cognitive load vs. traditional TV content; provides a calm, customizable backdrop.
- Works great for households, offices, and hospitality.

## Implementation Notes
- **Tech**: Swift + SwiftUI (tvOS), AVKit for playback, simple MVVM.
- **Architecture**: Lightweight models + view models; SwiftUI views with tvOS Focus Engine.
- **Performance**: Remote thumbnails and sample video URLs to avoid bundling large assets; easy to switch to local assets.

## Project Structure
- `AMBIENT/AMBIENTApp.swift`: App entry
- `AMBIENT/ContentView.swift`: Home grid and navigation
- `AMBIENT/PlayerView.swift`: Full-screen looping player + overlay
- `AMBIENT/Models.swift`: `AmbientScene`, `Playlist`, `SampleData`
- `AMBIENT/Assets.xcassets`: App assets (placeholders)

## Setup & Run
1. Open `AMBIENT.xcodeproj` in Xcode (tvOS target).
2. Build and run on Apple TV Simulator or device (tvOS 15+ recommended).
3. Navigate with the remote: focus cards; press select to play; use Back or overlay buttons to control playback.

## Customization
- Replace `SampleData.scenes` video URLs with your own CDN or local files.
- For local files, add videos to the app bundle and use `Bundle.main.url(forResource:withExtension:)` when constructing `AmbientScene.videoURL`.
- Extend playlists UI by adding a playlists section to the Home screen or a dedicated view.

## Roadmap (Next)
- Ambient audio mixing controls (volume, alternate soundscapes)
- Playlist playback and auto-advance
- Screensaver-style idle mode and subtle UI hints
- Settings for default scene, autoplay, loop style, and dim overlays
