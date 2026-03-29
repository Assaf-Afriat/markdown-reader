# MarkDown Reader

Native macOS Markdown reader built with SwiftUI and Xcode. It opens `.md` files in rendered preview mode by default, keeps editing opt-in, and is designed to feel like a lightweight native Markdown preview app instead of a text editor first.

## Features

- Native macOS document-based app for `.md`
- Preview-first reading flow
- In-window edit mode with standard save behavior
- Manual light and dark theme toggle
- Native toolbar icons, app icon, and Markdown document icon
- `Reload` support for rereading the file from disk

## Requirements

- macOS 14 or newer
- Xcode 26.4 or newer

## Build From Source

Open the project in Xcode:

```bash
open "MarkDown Reader.xcodeproj"
```

Build from Terminal:

```bash
xcodebuild -project "MarkDown Reader.xcodeproj" -scheme "MarkDown Reader" -configuration Debug build
```

Build a Release app bundle:

```bash
./Scripts/build-release.sh
```

## Install Signed Release

Public binary releases are intentionally deferred until Apple Developer signing and notarization are set up.

That means:

- the source project is ready for GitHub now
- local Debug and Release builds work today
- downloadable public app releases will be added later through GitHub Releases once Developer ID signing is available

## Install Local Build

1. Build the app in Xcode or run `./Scripts/build-release.sh`.
2. In Xcode, use `Product > Show Build Folder in Finder` to reveal the built `.app`.
3. Move `MarkDown Reader.app` into `/Applications`.

## Set As Default App For `.md`

1. In Finder, select any `.md` file.
2. Press `Cmd-I`.
3. Under `Open with`, choose `MarkDown Reader`.
4. Click `Change All...`.

## Development

Debug build:

```bash
xcodebuild -project "MarkDown Reader.xcodeproj" -scheme "MarkDown Reader" -configuration Debug build
```

Release build:

```bash
xcodebuild -project "MarkDown Reader.xcodeproj" -scheme "MarkDown Reader" -configuration Release build
```

Run tests:

```bash
xcodebuild test -project "MarkDown Reader.xcodeproj" -scheme "MarkDown Reader" -destination "platform=macOS,arch=arm64"
```

## Release Notes

- Bundle identifier: `com.afriatclaw.markdown-reader`
- Current version: `1.0` (`1`)
- Minimum macOS target: `14.0`
- Release distribution target: GitHub Releases
- Public unsigned binaries are intentionally not published

See [RELEASE.md](/Users/afriatclaw/MarkDown%20Reader/RELEASE.md) for the release checklist and future signing/notarization path.
