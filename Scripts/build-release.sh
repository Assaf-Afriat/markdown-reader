#!/usr/bin/env bash

set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
PROJECT_PATH="$ROOT_DIR/MarkDown Reader.xcodeproj"
SCHEME="MarkDown Reader"

xcodebuild \
  -project "$PROJECT_PATH" \
  -scheme "$SCHEME" \
  -configuration Release \
  build

APP_PATH="$(find "$HOME/Library/Developer/Xcode/DerivedData" -path "*Build/Products/Release/MarkDown Reader.app" -print -quit)"

if [[ -z "$APP_PATH" ]]; then
  echo "Release build finished, but the app bundle was not found in DerivedData." >&2
  exit 1
fi

echo "Release app:"
echo "$APP_PATH"
