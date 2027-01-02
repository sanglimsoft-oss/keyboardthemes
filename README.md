# Keyboard Themes

A themeable English and Korean keyboard for Android and iOS. Every theme is
free, there is no account and no ads, and what you type is not saved, logged or
sent anywhere.

| Themes | Editor | Set up |
|---|---|---|
| <img src="docs/themes.png" width="240" alt="Themes with a keyboard preview"> | <img src="docs/editor.png" width="240" alt="Theme editor"> | <img src="docs/setup.png" width="240" alt="Steps to turn the keyboard on"> |

## Features

- English QWERTY, Korean two-set (dubeolsik) with its own Hangul composer,
  numbers and symbols, emoji (system font).
- Shift and Caps Lock (double tap), hold to delete, language key, Enter key
  labelled by the kind of field.
- Slide along the space bar to move the cursor.
- Optional number row and key preview.
- 34 built-in themes. Make your own: colors, key shape, corner size, spacing,
  shadow, keyboard height, letter size, key opacity, background photo.
- Quick phrases shown above the keyboard.
- App in English and Korean, light and dark.

## Privacy

- The keyboards have no code that saves, logs or transmits typed text. Only the
  syllable being composed is held, in memory.
- The keyboards look at the text field in two cases only, and keep none of it.
  While you slide along the space bar, Android checks whether there is a
  character next to the cursor, to stop at either end. While a Hangul syllable
  is open, iOS checks that the text before the cursor still ends with it.
- No autocomplete, no learning.
- The Android release manifest has no `INTERNET` permission (the debug and
  profile manifests have it for Flutter tooling). The iOS extension does not
  request Full Access.
- On password fields, quick phrases and the key preview are off.
- The app writes one JSON file (themes, options, your phrases) that the keyboard
  reads. Android backup is turned off for the app.

## Structure

- `lib/` — the Flutter app: themes, editor, phrases, setup, settings.
- `packages/keyboardthemes_core/` — pure Dart: theme and settings model, Hangul
  composer, password field rules, shared case tables in `test_cases/`.
- `android/app/src/main/kotlin/` — `InputMethodService` keyboard.
- `ios/Keyboard/` — keyboard extension (App Group `group.app.keyboardthemes`).

## Build

```sh
flutter pub get
flutter run
```

iOS 15 or later. For a device build, set your own team and register the App
Group for both the app and the `Keyboard` target.

## Tests

The Dart, Kotlin and Swift composers and password rules read the same files.

```sh
(cd packages/keyboardthemes_core && dart test)
flutter test
(cd android && ./gradlew :app:testDebugUnitTest)
xcodebuild test -workspace ios/Runner.xcworkspace -scheme Runner \
  -destination 'platform=iOS Simulator,name=<your simulator>'
```

The Android unit tests use JUnit 4 (EPL-1.0), for tests only.

## Known limitations

- The native keyboards have not yet been verified on real devices.
- iOS shows its own keyboard on secure fields, so this keyboard does not appear
  there.
- iOS does not tell an app whether its keyboard is turned on. Reading the shared
  settings without Full Access needs checking on a device.
- The iOS keyboard replaces the open Hangul syllable by deleting and reinserting
  it; some text fields may behave differently.
- Android keys are drawn on a canvas and are not yet exposed to screen readers.
- Keys have no vibration or sound.

## License

Apache-2.0. See `LICENSE` and `NOTICE`.
