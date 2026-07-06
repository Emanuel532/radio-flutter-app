# Radio Flutter App - Deep Dive

This document provides a comprehensive mapping of the `radio-flutter-app` codebase. It outlines the project structure, dependencies, state management, and the overall logic of how the app functions.

## Overview
The **Radio App** is a Flutter application designed to stream live Romanian radio stations. It features a persistent bottom player (`InfoBar`), an expandable `NowPlayingSheetContent` bottom sheet, a favorites system saved locally, a dynamic sorting mechanism, a search function, a network connectivity checker, and a sleep timer. 

It heavily relies on the **Provider** package for state management and separates logic into `providers`, `models`, `screens`, and `widgets`.

## Dependencies (`pubspec.yaml`)
- `provider`: ^6.0.0 — Used for centralized state management across the application.
- `radio_player`: 1.1.0 — A plugin for audio streaming, background playback, and automatic metadata (ICY) parsing.
- `connectivity_plus`: ^2.3.6+1 — Monitors internet connection status to prevent crashes when offline.
- `path_provider`: ^2.0.11 — Used to locate the local filesystem path to save/read favorite stations.
- `flutter_svg`: ^2.3.0 — Renders high-quality `.svg` vector logos natively.

## Project Structure & Architecture

### 1. Application Entry (`main.dart`)
- **Initialization**: Bootstraps the application using `MultiProvider` to inject `RStations`, `UIData`, and `RPlayer` into the widget tree.
- **Network Monitoring**: The `_HomePageState` initializes a `Connectivity` stream subscription. If the connection drops, it alerts the `RPlayer` provider to stop playback.

### 2. State Management (`lib/providers/`)

#### `RPlayer` (`radio_player.dart`)
Handles everything related to audio playback and network awareness.
- **State**: Tracks `isRadioPlaying`, `isNewStationLoading`, `nowPlayingRadioTitle`, `nowPlayingRadioImage`, `currentMetadata` (e.g. song title), and `avemNet`.
- **Core Methods**:
  - `startRadio()`, `stopRadio()`, `changeStation()`: Controls the `RadioPlayer` instance and updates the Android MediaSession.
  - `amIConnected()`, `schimbariNet()`: Evaluates network status before streaming.

#### `RStations` (`radio_stations_data.dart`)
Manages the list of radio stations, data initialization, sorting, and favorites.
- **Data Initialization**: Uses `loadDefaultStations()` to asynchronously fetch station data from `assets/romania_stations.json` (which contains `title`, `url`, `imageUrl`, and a `popularityIndex`). It then merges this JSON data with the user's saved favorites (`readUserData()`).
- **Sorting Logic**: Stations can be sorted dynamically via `setSortOption()` (supports `popularity` vs `alphabetical`).
- **Local Storage**: Uses `path_provider` to write a `counter.txt` file (JSON-encoded) to persist user favorites across app launches.

### 3. Models (`lib/models/`)
#### `RadioStation` (`radio_station.dart`)
- **Fields**: `title`, `url`, `imageUrl`, `isFavorite`, `popularityIndex`.

### 4. Screens (`lib/screens/`)
- **`RadioStationsScreen`**: The default home screen. Displays a `ListView.builder` of `RadioStationBox` widgets.
- **`SearchScreen`**: Filters the full list of stations based on the string in `RStations.valoareCautare`.
- **`SettingsScreen`**: Currently a placeholder screen.

### 5. Key Widgets (`lib/widgets/`)
- **`RadioStationBox`**: The individual card UI for a radio station. Redesigned with a modern Material 3 `ListTile`. It detects `.svg` extensions to route to `SvgPicture.network` or falls back to `Image.network` (with a strict `User-Agent` header for Wikipedia image support). Uses `BoxFit.contain` to prevent wide logos from cropping.
- **`InfoBar`**: The persistent bottom player bar. Tapping it opens the `NowPlayingSheetContent`.
- **`NowPlayingSheetContent`**: A modern bottom sheet that displays the large station logo, song metadata, and volume slider. It attaches a direct listener to the `RPlayer` in its `initState` to dynamically `setState()` and update the `currentMetadata` string in real-time as the stream emits new song titles.
- **`AppBarRadioApp`**: A custom `AppBar` that includes a search icon and a `PopupMenuButton` filter to toggle sorting between Popularity and Alphabetical.

### 6. Native Android Configuration
- **`AndroidManifest.xml`**: The application label is set to "Radio Romania".
- **Media Notification**: Uses a custom vector drawable (`exo_notification_small_icon.xml`) and a `colorPrimary` definition in `styles.xml` to theme the Android system control center UI natively.

## Summary of App Flow
1. **Launch**: App boots up, initializes Providers, and `RadioStationsScreen` triggers `loadDefaultStations()` to read the JSON asset bundle and merge it with local favorites.
2. **Playback**: Tapping a station routes to `RPlayer.changeStation()`. The stream begins, and the ICY metadata is parsed to update the notification tab and the `NowPlayingSheetContent` dynamically.
3. **Favorites**: Tapping the heart icon updates the model and serializes the state to disk.