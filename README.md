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

1. Open `TimerApp.xcodeproj` in Xcode:
   ```bash
   open TimerApp.xcodeproj
   ```
2. Select the **TimerApp** scheme.
3. Press `Cmd + R` (or click the ▶ Run button) to build and launch.

The app has no dock icon or window — after launching, look for the countdown in the **menu bar** (top-right of the screen) and click it to open the timer controls.

## Regenerating the Xcode project (optional)

The project file is generated from `project.yml` using [XcodeGen](https://github.com/yonaskolb/XcodeGen). You only need this if you change `project.yml` or add/remove source files:

```bash
brew install xcodegen
xcodegen generate
```
