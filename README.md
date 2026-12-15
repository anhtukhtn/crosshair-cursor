# Crosshair Cursor

A macOS menu bar app that draws one horizontal line and one vertical line through the cursor.

## Behaviour

- The lines span the full width and the full height of the screen that contains the cursor.
- The lines follow the cursor at the refresh rate of that screen.
- The lines ignore clicks, so every app below them works normally.
- The lines stay visible on every Space and above full-screen apps.
- The app needs no system permission.
- The app can launch at login. This setting is off by default.

## Usage

| Task | Action |
|---|---|
| Build | `./scripts/build-app.sh` |
| Start | `open "build/Crosshair Cursor.app"` |
| Change the color or the alpha | Menu bar icon → **Settings…** |
| Launch the app at login | Menu bar icon → **Settings…** → **Launch at Login** |
| Open the settings when the notch hides the icon | Open the app again |
| Stop | Menu bar icon → **Quit Crosshair Cursor** |
| Run the tests | `swift test` |
| Draw the app icon again | `swift scripts/generate-icon.swift` |

Move the app to its permanent folder, for example `/Applications`, before you turn on **Launch at Login**.

Requirements: macOS 14 or later, and Xcode 26 or later for the build.

## Structure

| Folder | Purpose |
|---|---|
| `Sources/CrosshairCursor/App` | Starts the app and connects the modules |
| `Sources/CrosshairCursor/Style` | Stores the color and the alpha, the single source of truth |
| `Sources/CrosshairCursor/Overlay` | Calculates and draws the lines, one overlay per screen |
| `Sources/CrosshairCursor/Login` | Reads and changes the login item state in macOS |
| `Sources/CrosshairCursor/Settings` | Shows the settings window |
| `Sources/CrosshairCursor/MenuBar` | Shows the menu bar icon and its menu |
| `Resources` | Contains `Info.plist` and the app icon |
| `scripts` | Builds the `.app` bundle and draws the app icon |

The line thickness is the constant `CrosshairGeometry.thickness`, 1 point.
