import 'package:flutter/material.dart';

/// The color this app is recognized by. Everything else is shared by all apps.
const appSeed = Color(0xFF7A5570);

ThemeData appTheme(Brightness brightness) => ThemeData(
  colorScheme: ColorScheme.fromSeed(
    seedColor: appSeed,
    brightness: brightness,
  ),
);
