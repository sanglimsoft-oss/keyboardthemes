# keyboardthemes_core

Pure Dart logic of Keyboard Themes: theme and settings model, the built-in
themes, two-set Hangul composition and the password field rules.

`test_cases/*.tsv` is the single source of truth for the Hangul composer and
the password rules. The Dart, Kotlin and Swift implementations are each tested
against these files.

```sh
dart test
```
