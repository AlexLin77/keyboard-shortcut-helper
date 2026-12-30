#!/bin/bash
# Builds the universal app and a disk image in dist/.
#
# To notarize, set both of these (needs an Apple Developer Program membership):
#   SIGN_IDENTITY   e.g. "Developer ID Application: Your Name (TEAMID)"
#   NOTARY_PROFILE  a profile saved with: xcrun notarytool store-credentials
set -euo pipefail
cd "$(dirname "$0")/.."

name="Alex's Shortcut of the Day"
app="dist/$name.app"
dmg="dist/Alexs-Shortcut-of-the-Day.dmg"
identity="${SIGN_IDENTITY:-}"
profile="${NOTARY_PROFILE:-}"
if [[ -n "$identity" && -z "$profile" ]] || [[ -z "$identity" && -n "$profile" ]]; then
    echo "Set both SIGN_IDENTITY and NOTARY_PROFILE, or neither." >&2
    exit 1
fi

# One build per architecture: SwiftPM's combined build needs Xcode.
binaries=()
for arch in arm64 x86_64; do
    options=(-c release --product ShortcutHelper --triple "$arch-apple-macosx12.0" --scratch-path ".build/$arch")
    swift build "${options[@]}"
    binaries+=("$(swift build "${options[@]}" --show-bin-path)/ShortcutHelper")
done

rm -rf "$app" "$dmg"
mkdir -p "$app/Contents/MacOS" "$app/Contents/Resources"
lipo -create "${binaries[@]}" -output "$app/Contents/MacOS/ShortcutHelper"
strip -S -x "$app/Contents/MacOS/ShortcutHelper"
cp Resources/Info.plist "$app/Contents/Info.plist"
cp Resources/shortcuts.json Resources/AppIcon.icns "$app/Contents/Resources/"

if [[ -n "$identity" ]]; then
    codesign --force --options runtime --timestamp --sign "$identity" "$app"
else
    codesign --force --sign - "$app"
fi
codesign --verify --strict "$app"

staging="$(mktemp -d)"
trap 'rm -rf "$staging"' EXIT

if [[ -n "$identity" ]]; then
    ditto -c -k --keepParent "$app" "$staging/app.zip"
    xcrun notarytool submit "$staging/app.zip" --keychain-profile "$profile" --wait
    xcrun stapler staple "$app"
fi

mkdir "$staging/image"
ditto "$app" "$staging/image/$name.app"
ln -s /Applications "$staging/image/Applications"
hdiutil create -quiet -volname "$name" -srcfolder "$staging/image" -fs HFS+ -format UDZO "$dmg"

if [[ -n "$identity" ]]; then
    codesign --timestamp --sign "$identity" "$dmg"
    xcrun notarytool submit "$dmg" --keychain-profile "$profile" --wait
    xcrun stapler staple "$dmg"
fi

echo "Built $app"
echo "Built $dmg"
