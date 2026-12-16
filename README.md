# Crosshair Cursor

A macOS menu bar app that draws one horizontal line and one vertical line through the cursor.

## Behaviour

- The lines span the full width and the full height of the screen that contains the cursor.
- The lines follow the cursor at the refresh rate of that screen.
- The lines ignore clicks, so every app below them works normally.
- The lines stay visible on every Space and above full-screen apps.
- Each click shows a circle at the cursor. The circle shrinks and fades out. It uses the line color and the line alpha. This effect is on by default.
- The lines and the click effect need no system permission.
- The optional typing effect shows a small crosshair on each typed character. The crosshair shrinks and fades out.
- The app can launch at login. This setting is off by default.

## Usage

| Task | Action |
|---|---|
| Build | `./scripts/build-app.sh` |
| Start | `open "build/Crosshair Cursor.app"` |
| Change the color or the alpha | Menu bar icon → **Settings…** |
| Turn the click effect on or off | Menu bar icon → **Settings…** → **Click Effect** |
| Change the size of the circle | Menu bar icon → **Settings…** → **Circle Size**, 20 to 300 points |
| Turn on the typing effect | Menu bar icon → **Settings…** → **Typing Effect**, then allow **Accessibility** in System Settings |
| Change the size of the typing crosshair | Menu bar icon → **Settings…** → **Crosshair Size**, 10 to 400 points |
| Move the typing crosshair away from the character | Menu bar icon → **Settings…** → **Horizontal Offset** and **Vertical Offset**, −100 to 100 points |
| Enter an exact value | Menu bar icon → **Settings…** → type a number in the field next to the slider. A number outside the range becomes the nearest limit |
| Launch the app at login | Menu bar icon → **Settings…** → **Launch at Login** |
| Open the settings when the notch hides the icon | Open the app again |
| Stop | Menu bar icon → **Quit Crosshair Cursor** |
| Run the tests | `swift test` |
| Draw the app icon again | `swift scripts/generate-icon.swift` |

Move the app to its permanent folder, for example `/Applications`, before you turn on **Launch at Login**.

Requirements: macOS 14 or later, and Xcode 26 or later for the build.

## Typing effect

- The effect uses the line color and the line alpha. It is off by default.
- A positive horizontal offset moves the crosshair to the right. A positive vertical offset moves it up.
- The app needs the Accessibility permission to detect keys and to find the text caret in other apps.
- The app does not store or send the typed characters.
- The effect does not appear in password fields or in the Crosshair Cursor windows.
- The effect does not appear in apps that do not report the caret position to macOS.
- Electron apps such as Slack can need a few seconds before the first effect appears.
- The VS Code editor reports only the line of the caret, so the effect does not appear there.
- The permission stays valid after a rebuild only when the Mac has an Apple Development certificate.

## Structure

| Folder | Purpose |
|---|---|
| `Sources/CrosshairCursor/App` | Starts the app and connects the modules |
| `Sources/CrosshairCursor/Style` | Stores the color and the alpha, the single source of truth |
| `Sources/CrosshairCursor/Overlay` | Calculates and draws the lines and the effects, one overlay per screen |
| `Sources/CrosshairCursor/Login` | Reads and changes the login item state in macOS |
| `Sources/CrosshairCursor/Click` | Detects mouse clicks and stores the click effect setting |
| `Sources/CrosshairCursor/Typing` | Detects typed characters and finds their position on the screen |
| `Sources/CrosshairCursor/Settings` | Shows the settings window |
| `Sources/CrosshairCursor/MenuBar` | Shows the menu bar icon and its menu |
| `Sources/CrosshairCursor/Support` | Contains small shared helpers |
| `Resources` | Contains `Info.plist` and the app icon |
| `scripts` | Builds the `.app` bundle and draws the app icon |

The line thickness is the constant `CrosshairGeometry.thickness`, 1 point.
