# Chaplin SwiftUI shell

This folder contains a SwiftUI-native shell for Chaplin that wraps the packaged
PyInstaller backend. The executable target expects the PyInstaller-produced
`Chaplin` binary (from `dist/Chaplin.app/Contents/MacOS/Chaplin`) to be copied
into the Swift bundle so the UI can start and monitor the Python pipeline.

## Building

1. Open `macos/ChaplinUI` in Xcode 15 on macOS 13 or newer.
2. Copy the built backend binary into `ChaplinUI/Resources/Chaplin` or adjust
   `ChaplinBackend.executableURL` to your path.
3. Archive the app from Xcode or run `swift build` for development.

> The Linux CI container cannot compile SwiftUI; run these steps on macOS to
> produce a signed, distributable app.
