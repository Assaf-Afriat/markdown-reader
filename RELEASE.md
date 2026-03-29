# Release Checklist

This project is ready for source releases now and signed binary releases later.

## Source Release

1. Update `CFBundleShortVersionString` and `CFBundleVersion` if needed.
2. Run:

```bash
xcodebuild -project "MarkDown Reader.xcodeproj" -scheme "MarkDown Reader" -configuration Debug build
xcodebuild -project "MarkDown Reader.xcodeproj" -scheme "MarkDown Reader" -configuration Release build
xcodebuild test -project "MarkDown Reader.xcodeproj" -scheme "MarkDown Reader" -destination "platform=macOS,arch=arm64"
```

3. Verify the Release app opens `.md` files and still renders preview/edit correctly.
4. Push the repo and publish a GitHub source release if desired.
5. Do not upload unsigned app binaries to GitHub Releases.

## Future Signed Binary Release

Complete these steps only after an Apple Developer Program account is available:

1. Enable code signing for Release builds.
2. Turn on hardened runtime for Release builds.
3. Sign with `Developer ID Application`.
4. Notarize the packaged artifact with Apple.
5. Staple the notarization ticket.
6. Verify the app downloads and opens on a clean Mac with normal Gatekeeper behavior.
7. Upload the notarized artifact to GitHub Releases.
