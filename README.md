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
- The typing effect also covers the blinking insertion point with a steady line in the line color.
- The event display shows keys, clicks, pointer moves, scrolls, and trackpad gestures at the bottom-right corner of the screen. This display is on by default.
- The app can launch at login. This setting is off by default.

## Usage

| Task | Action |
|---|---|
| Build | `./scripts/build-app.sh` |
| Start | `open "build/Crosshair Cursor.app"` |
| Change the color or the alpha | Menu bar icon → **Settings…** |
| Change the width of the cursor lines | Menu bar icon → **Settings…** → **Line Width**, 1 to 20 points, 1 by default |
| Turn the click effect on or off | Menu bar icon → **Settings…** → **Click Effect** |
| Change the size of the circle | Menu bar icon → **Settings…** → **Circle Size**, 20 to 300 points |
| Turn on the typing effect | Menu bar icon → **Settings…** → **Typing Effect**, then allow **Accessibility** in System Settings |
| Change the size of the typing crosshair | Menu bar icon → **Settings…** → **Crosshair Size**, 10 to 400 points |
| Change the line width of the typing crosshair | Menu bar icon → **Settings…** → **Crosshair Line Width**, 1 to 20 points, 2 by default |
| Move the typing crosshair away from the character | Menu bar icon → **Settings…** → **Horizontal Offset** and **Vertical Offset**, −100 to 100 points |
| Change the line alpha during text input | Menu bar icon → **Settings…** → **Typing Line Alpha**, 0 to 100 percent |
| Turn the caret line on or off | Menu bar icon → **Settings…** → **Caret Line** |
| Move the caret line | Menu bar icon → **Settings…** → **Caret Line Position**, −10 to 10 points. A negative value moves the line to the left |
| Change the width of the caret line | Menu bar icon → **Settings…** → **Caret Line Width**, 1 to 20 points |
| Change the height of the caret line | Menu bar icon → **Settings…** → **Caret Line Height**, 10 to 200 percent of the height of the insertion point |
| Find a setting | Menu bar icon → **Settings…**. The settings are grouped in titled sections: Cursor Lines, Click Effect, Typing Effect, Caret Line, Event Display, Event Appearance, Startup. The window scrolls |
| Enter an exact value | Menu bar icon → **Settings…** → type a number in the field next to the slider. A number outside the range becomes the nearest limit. A decimal point and a decimal comma both work |
| Turn the event display on or off | Menu bar icon → **Show Events**, or Menu bar icon → **Settings…** → **Event Display**. A check mark shows that the display is on |
| Change the event text | Menu bar icon → **Settings…** → **Text Size**, 10 to 40 points, and **Text Weight**, Light to Bold |
| Change the fill of the events | Menu bar icon → **Settings…** → **Fill Color**, **Fill Width**, 0 to 40 points, and **Fill Height**, 0 to 20 points |
| Change the event colors and the border | Menu bar icon → **Settings…** → **Text Color**, **Border Width**, 0 to 6 points, and **Border Color** |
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
- The cursor lines change to **Typing Line Alpha** while a text input of another app has the focus.
- The cursor lines return to **Line Alpha** while the pointer moves. They dim again 0.5 seconds after the pointer stops.
- Some apps do not report their focused text input to macOS. There, the lines change while you type and return 1 second after the last character.
- The app checks the focus 4 times per second.
- Electron apps, such as VS Code, hide their accessibility data by default. While the effect is on, the app turns this data on for each Electron app that comes to the front, by setting `AXManualAccessibility`. The data stays on until that app quits.
- The lines keep **Line Alpha** while the Crosshair Cursor settings are in front, so you can see your adjustments.
- The cursor lines never become stronger during text input. A typing alpha above the line alpha has no effect.
- Return, Delete, the arrow keys, and shortcuts do not count as typing.
- The app needs the Accessibility permission to detect keys and to find the text caret in other apps.
- The app does not store or send the typed characters.
- The effect does not appear in password fields or in the Crosshair Cursor windows.
- The effect does not appear in apps that do not report the caret position to macOS.
- Electron apps such as Slack can need a few seconds before the first effect appears.
- The VS Code editor reports only the line of the caret, so the effect does not appear there.
- The permission stays valid after a rebuild only when the Mac has an Apple Development certificate.

## Caret line

- The caret line is a part of the typing effect. It is on by default and works only while **Typing Effect** is on.
- The line uses the line color. It has no alpha, so the blinking insertion point below it stays hidden.
- The line appears only in a text input: a text field, a text area, a combo box, or editable web content. Web pages report a caret at the last click position also on text lines and buttons, so other elements get no line.
- The app checks the caret position about 80 times per second while the caret moves and for 1 second after that.
- The app checks about 30 times per second while the caret rests, and 4 times per second while no caret is visible.
- At position 0, the line starts at the left edge of the real insertion point. The standard width is 3 points.
- The line and the insertion point have the same vertical center at every height. Below 100 percent, the ends of the insertion point stay visible.
- A new position, width, or height is visible after you return to a text field, because the line is hidden while the settings are in front.
- Chrome reports the caret position in whole points. An edge of the insertion point, 0.5 points wide, can stay visible at some positions. A **Caret Line Position** of −0.5 or −1 covers it.
- The line can follow the caret with a short delay while you type or scroll.
- The line is hidden while text is selected, and while the Crosshair Cursor windows are in front.
- The line does not appear in apps that do not report the caret position to macOS.
- The line does not appear in empty web fields, because Chrome reports no caret position there. It appears after the first character.
- The line position is calculated for left-to-right text only.

## Event display

- The display appears on the screen with the pointer, above the Dock, 20 points from the edges.
- The standard text is 16 points with the weight Regular. The corners grow with the text size.
- The standard fill is black with 70 percent alpha. **Fill Width** is the space at the left and the right of the text, 9 points by default. **Fill Height** is the space above and below the text, 4 points by default.
- The standard text color is white. The standard border width is 0, which hides the border. **Border Color** is available when the border width is above 0.
- A new text size, weight, color, or border is visible with the next event in another app.
- Each entry stays 2 seconds after its last event. At most 5 entries are visible. The newest entry is at the bottom.
- Typed characters join into one entry. The entry keeps the newest 24 characters.
- Shortcuts and keys without a character show the modifier symbols and the key, for example **⇧⌘K**, **↩**, **⎋**, **F5**.
- A repeated shortcut or click shows a count, for example **⌘Z ×3**.
- Clicks show the button and double clicks, for example **⌘ Left Click**, **Left Double Click**.
- Pointer moves, scrolls, drags, zooms, and rotations show one entry while they continue, for example **Mouse Move**.
- Clicks, pointer moves, scrolls, and gestures need no permission. Keys need the Accessibility permission.
- The display does not show events in the Crosshair Cursor windows.
- The display does not show keys in password fields, because macOS does not deliver them.
- The display does not show modifier keys alone, mouse button releases, or the scroll after the fingers leave the trackpad.
- System gestures, such as the 3-finger swipe for Mission Control, do not reach the app.
- The app does not store or send the events.

## Structure

| Folder | Purpose |
|---|---|
| `Sources/CrosshairCursor/App` | Starts the app and connects the modules |
| `Sources/CrosshairCursor/Style` | Stores the color and the alpha, the single source of truth |
| `Sources/CrosshairCursor/Overlay` | Calculates and draws the lines and the effects, one overlay per screen |
| `Sources/CrosshairCursor/Login` | Reads and changes the login item state in macOS |
| `Sources/CrosshairCursor/Click` | Detects mouse clicks and stores the click effect setting |
| `Sources/CrosshairCursor/EventDisplay` | Converts input events to text and stores the recent events |
| `Sources/CrosshairCursor/Typing` | Detects typed characters, the caret position, and focused text inputs |
| `Sources/CrosshairCursor/Settings` | Shows the settings window |
| `Sources/CrosshairCursor/MenuBar` | Shows the menu bar icon and its menu |
| `Sources/CrosshairCursor/Support` | Contains small shared helpers |
| `Resources` | Contains `Info.plist` and the app icon |
| `scripts` | Builds the `.app` bundle and draws the app icon |

The line thickness is the constant `CrosshairGeometry.thickness`, 1 point.
