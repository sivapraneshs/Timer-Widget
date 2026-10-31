# TimerApp

A lightweight macOS menu bar countdown timer, built with SwiftUI.

## Requirements

- macOS 13.0 (Ventura) or later
- Xcode 15 or later

## Getting the code

Clone the repository:

```bash
git clone <your-repo-url>
cd Timer_App
```

## Running the app

### Option A: Run from Xcode (development)

1. Open `TimerApp.xcodeproj` in Xcode:
   ```bash
   open TimerApp.xcodeproj
   ```
2. Select the **TimerApp** scheme.
3. Press `Cmd + R` (or click the ▶ Run button) to build and launch.

Note: an app launched this way is attached to Xcode's debugger and quits when Xcode quits or you stop the scheme. Use Option B for a timer that keeps running on its own.

### Option B: Build a standalone app (keeps running after Xcode quits)

Build a Release version and install it to `/Applications` — once launched this way, the app runs as its own process and is completely independent of Xcode:

```bash
xcodebuild -project TimerApp.xcodeproj -scheme TimerApp -configuration Release -derivedDataPath build clean build
cp -R "build/Build/Products/Release/TimerApp.app" "/Applications/TimerApp.app"
open /Applications/TimerApp.app
```

To have it launch automatically at login, add `TimerApp` in **System Settings → General → Login Items & Extensions**.

The app has no dock icon or window — after launching, look for the countdown in the **menu bar** (top-right of the screen) and click it to open the timer controls.

## Regenerating the Xcode project (optional)

The project file is generated from `project.yml` using [XcodeGen](https://github.com/yonaskolb/XcodeGen). You only need this if you change `project.yml` or add/remove source files:

```bash
brew install xcodegen
xcodegen generate
```
