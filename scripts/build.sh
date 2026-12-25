#!/usr/bin/env bash
# Build NotchStats from source. Default: build into build/ and install to ~/Applications.
# BUILD_ONLY=1 ./scripts/build.sh   -> build only (do not install)
# NO_OPEN=1 ./scripts/build.sh      -> do not launch after installing
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
APP_NAME="NotchStats"
BUILD_DIR="$ROOT/build"
APP="$BUILD_DIR/$APP_NAME.app"
BIN="$APP/Contents/MacOS/$APP_NAME"
SDK="${MACOS_SDK:-}"
ARCH="$(uname -m)"

echo "==> Building $APP_NAME ($ARCH, macOS 13+)"
rm -rf "$APP"
mkdir -p "$APP/Contents/MacOS" "$APP/Contents/Resources"

ARGS=(-O -framework Cocoa -target "$ARCH-apple-macos13.0")
if [[ -n "$SDK" && -d "$SDK" ]]; then
  ARGS+=(-sdk "$SDK")
elif [[ -d "/Library/Developer/CommandLineTools/SDKs/MacOSX15.4.sdk" ]]; then
  ARGS+=(-sdk "/Library/Developer/CommandLineTools/SDKs/MacOSX15.4.sdk")
fi
swiftc "${ARGS[@]}" "$ROOT/main.swift" -o "$BIN"
chmod +x "$BIN"

cp "$ROOT/Support/Info.plist" "$APP/Contents/Info.plist"
# Copy optional local assets (i18n, and any logos/audio you add yourself).
if [[ -d "$ROOT/Resources" ]]; then
  cp -R "$ROOT/Resources/." "$APP/Contents/Resources/"
fi

# Optional build number (set by packaging scripts); default is "dev" in Info.plist.
if [[ -n "${NOTCHSTATS_BUILD_ID:-}" ]]; then
  /usr/libexec/PlistBuddy -c "Set :CFBundleVersion $NOTCHSTATS_BUILD_ID" "$APP/Contents/Info.plist" >/dev/null 2>&1 || true
fi

codesign --force --sign - "$APP" >/dev/null 2>&1 || true
codesign --verify --deep --strict "$APP" >/dev/null 2>&1 || true
echo "==> Built: $APP"

if [[ "${BUILD_ONLY:-0}" == "1" ]]; then
  echo "==> BUILD_ONLY=1: skipped install"
  exit 0
fi

DEST="$HOME/Applications/$APP_NAME.app"
echo "==> Installing to $DEST"
mkdir -p "$(dirname "$DEST")"
rm -rf "$DEST"
ditto "$APP" "$DEST"
if [[ "${NO_OPEN:-0}" != "1" ]]; then
  open "$DEST"
fi
echo "==> Done. Hover the top-center notch to open NotchStats."
