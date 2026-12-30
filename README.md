# Alex's Shortcut of the Day

A small Mac app that teaches you one keyboard or mouse shortcut a day, for macOS, Safari and Chrome. It appears the first time you log in or wake your Mac each day.

Works on macOS 12 Monterey and later, on Intel and Apple silicon Macs.

## Install

1. Open `Alexs-Shortcut-of-the-Day.dmg` and drag the app to **Applications**.
2. Open the app from Applications. macOS blocks it the first time because Apple hasn't checked it. To allow it:
   - **macOS 15 and later:** close the warning, open **System Settings > Privacy & Security**, scroll down and click **Open Anyway**.
   - **macOS 12 to 14:** Control-click the app in Applications, choose **Open**, then click **Open** again.

You only do this once. Macs managed by a company or school may not allow it.

macOS may then tell you that the app added a background item. That is how it opens when you log in.

## Use

- **Previous / Next** browse every shortcut. They don't change which one you get tomorrow.
- **Try It** checks whether you pressed the right keys. It's unavailable for shortcuts that macOS handles itself and for trackpad gestures.
- **Show each day** turns the daily pop-up on or off.
- Close the window with the X, Esc or Command-W. To see today's shortcut again, open the app again.
- Command-Q quits the app until you next log in or open it.

## Uninstall

Untick **Show each day**, press Command-Q, then move the app to the Trash.

## Develop

Needs the Swift compiler from Xcode or Apple's Command Line Tools (`xcode-select --install`).

```sh
scripts/test.sh               # run the tests (needs Swift 6 or later)
scripts/build-app.sh          # build the app and disk image in dist/
swift scripts/make-icon.swift # redraw the icon
```

### Add a shortcut

Add an entry to `Resources/shortcuts.json`. Shortcuts appear in file order.

```json
{"id": "finder-new-folder", "app": "Finder", "keys": ["command", "shift", "n"], "title": "Create a new folder", "detail": "What it does and when to use it.", "check": "key"}
```

- `id` must be unique and should never change, because the app uses it to remember its place.
- `app` is the name shown above the shortcut. To give a new app its logo, add it to `Sources/ShortcutHelper/AppIcon.swift`.
- `keys` lists the modifiers (`command`, `option`, `shift`, `control`), then a lowercase key or a gesture.
- `check` is what Try It listens for: `key`, `click`, `doubleClick`, or `none` if an app can't detect it.

### Notarize

With an Apple Developer Program membership, the build script can have Apple check the app so that it opens on other Macs without being blocked:

```sh
xcrun notarytool store-credentials shortcut-notary
SIGN_IDENTITY="Developer ID Application: Your Name (TEAMID)" NOTARY_PROFILE=shortcut-notary scripts/build-app.sh
```
