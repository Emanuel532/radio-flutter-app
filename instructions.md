# Radio Flutter App - Deep Dive

This document provides a comprehensive mapping of the `radio-flutter-app` codebase. It outlines the project structure, dependencies, state management, and the overall logic of how the app functions.

## Overview
The **Radio App** is a Flutter application designed to stream live Romanian radio stations (e.g., Rock FM, Digi FM, Europa FM, Radio Romania). It features a persistent bottom player (`InfoBar`), a favorites system saved locally, a search function, a network connectivity checker, and a sleep timer to automatically close the app. 

It heavily relies on the **Provider** package for state management and separates logic into `providers`, `models`, `screens`, and `widgets`.

## Dependencies (`pubspec.yaml`)
- `provider`: ^6.0.0 — Used for centralized state management across the application.
- `radio_player`: 1.1.0 (loaded from a local path) — A plugin for audio streaming and background playback.
- `connectivity_plus`: ^2.3.6+1 — Monitors internet connection status (WiFi, Mobile) to prevent crashes or infinite loading states when offline.
- `path_provider`: ^2.0.11 — Used to locate the local filesystem path to save/read favorite stations.

## Project Structure & Architecture

### 1. Application Entry (`main.dart`)
- **Initialization**: Bootstraps the application using `MultiProvider` to inject `RStations`, `UIData`, and `RPlayer` into the widget tree.
- **Network Monitoring**: The `_HomePageState` initializes a `Connectivity` stream subscription to listen for network changes globally. If the connection drops, it alerts the `RPlayer` provider to stop playback.
- **Routing**: Sets up routes for `RadioStationsScreen` (Home), `RadioStationsFavoritesScreen`, `SearchScreen`, and `SettingsScreen`.

### 2. State Management (`lib/providers/`)
The app uses three main ChangeNotifier providers to handle global state:

#### `RPlayer` (`radio_player.dart`)
Handles everything related to audio playback and network awareness.
- **State**: Tracks `isRadioPlaying`, `isNewStationLoading`, `nowPlayingRadioTitle`, `nowPlayingRadioImage`, and `avemNet` (whether the device has internet).
- **Core Methods**:
  - `startRadio()`, `stopRadio()`, `changeStation()`: Controls the `RadioPlayer` instance.
  - `amIConnected()`, `schimbariNet()`: Evaluates network status before attempting to stream.
  - `stopRadioAfter(Duration)`: Implements a sleep timer. It runs a `Timer` that calls `exit(0)` (closing the app) after the specified duration.

#### `RStations` (`radio_stations_data.dart`)
Manages the list of radio stations, favorites logic, and search state.
- **State**: Contains a hardcoded list of `RadioStation` objects (Romanian stations). Keeps track of the current active screen (`ecranDeschis`), search query (`valoareCautare`), and favorite toggle state.
- **Core Methods**:
  - `changeFavoriteStatus(String title)`: Toggles the favorite status of a station.
  - `getFavoriteList`: Returns a filtered list of stations where `isFavorite` is true.
  - **Local Storage**: Uses `path_provider` to read/write `counter.txt` (which actually stores the JSON-encoded list of stations to persist user favorites across app launches). `savesDataLocally()` and `readUserData()` handle the serialization/deserialization.

#### `UIData` (`ui_data.dart`)
- Keeps track of the software keyboard height (`_keyBoardHeight`) so the UI can dynamically adjust and prevent the persistent `InfoBar` from being covered by the keyboard during searches.

### 3. Models (`lib/models/`)
#### `RadioStation` (`radio_station.dart`)
- A simple data model representing a radio station.
- **Fields**: `title` (String), `url` (String), `imageUrl` (String), `isFavorite` (bool).
- **Methods**: `toJson()` to assist with the local storage serialization in `RStations`.

### 4. Screens (`lib/screens/`)
- **`RadioStationsScreen`**: The default home screen. Displays the full list of radio stations using a `ListView.builder` of `RadioStationBox` widgets. Includes the `InfoBar` at the bottom. Calls `readUserData()` on `initState` to load favorites.
- **`RadioStationsFavoritesScreen`**: Similar layout to the home screen but fetches the list using `RStations.getFavoriteList`. Shows a fallback message if no favorites are selected.
- **`SearchScreen`**: Wrapped in a `WillPopScope` to clear the search query on exit. Filters the full list of stations based on the string in `RStations.valoareCautare`.
- **`SettingsScreen`**: Currently a placeholder screen with a basic `AppBarRadioApp` and a centered text widget.

### 5. Key Widgets (`lib/widgets/`)
- **`RadioStationBox`**: The individual card UI for a radio station. Redesigned using a modern Material 3 `ListTile` wrapped in a rounded `Material` container. It handles taps to change the station and toggles favorite status. Highlights itself nicely if it matches the currently playing station.
- **`InfoBar`**: The persistent bottom player bar. Redesigned with a modern Material 3 `primaryContainer` color, rounded top corners, and a subtle shadow. Displays a `CircularProgressIndicator` while loading, and the station's image/title/controls otherwise. The anti-pattern of attaching a stream listener inside the `build()` method was removed; `RPlayer` now listens to the `stateStream` globally.
- **`RadioDrawer`**: A side navigation menu. Allows the user to switch between "Posturi" (All Stations), "Favorite", access the "Temporizator" (Timer), and "Setari" (Settings).
- **`TimerDialogMenu`**: An `AlertDialog` triggered from the Drawer. Provides options to close the app automatically after predefined intervals.
- **`AppBarRadioApp`**: A custom `AppBar` that includes a search icon.
- **`NoNetworkConnectionWidget`**: A fallback widget displayed in the main body when `RPlayer.avemNet` is false.

## Summary of App Flow
1. **Launch**: App boots up `main.dart`, injects Providers, and listens to connectivity.
2. **Home**: `RadioStationsScreen` loads and calls `readUserData()` to fetch previous favorites from local storage.
3. **Playback**: Tapping a `RadioStationBox` stops any current playback, sets `isNewStationLoading`, sets the new URL in `RadioPlayer`, and begins streaming. The `InfoBar` reacts to these state changes globally.
4. **Favorites**: Tapping the heart icon updates the `RadioStation` model's `isFavorite` flag and immediately serializes the entire list to a JSON file (`counter.txt`) via `path_provider`.
5. **Sleep Timer**: Users can open the `RadioDrawer`, click "Temporizator", and select a time. A Dart `Timer` starts counting down and eventually invokes `exit(0)`.