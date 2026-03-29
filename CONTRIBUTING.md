# Contributing

## Requirements

- macOS 14 or newer
- Xcode 26.4 or newer
- Command line tools configured with:

```bash
xcode-select -p
```

## Open The Project

```bash
open "MarkDown Reader.xcodeproj"
```

## Build

Debug build:

```bash
xcodebuild -project "MarkDown Reader.xcodeproj" -scheme "MarkDown Reader" -configuration Debug build
```

Release build:

```bash
xcodebuild -project "MarkDown Reader.xcodeproj" -scheme "MarkDown Reader" -configuration Release build
```

## Test

```bash
xcodebuild test -project "MarkDown Reader.xcodeproj" -scheme "MarkDown Reader" -destination "platform=macOS,arch=arm64"
```

## Notes For Contributors

- The app is source-available and ready for GitHub publishing.
- Public binary releases are intentionally deferred until Developer ID signing and notarization are set up.
- Do not enable ad hoc public releases as a substitute for proper notarized distribution.
