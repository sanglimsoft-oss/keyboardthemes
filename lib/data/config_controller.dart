import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:keyboardthemes_core/keyboardthemes_core.dart';

import 'platform.dart';
import 'store.dart';

final platformProvider = Provider<KeyboardPlatform>(
  (ref) => throw UnimplementedError(),
);
final storeProvider = Provider<ConfigStore>(
  (ref) => throw UnimplementedError(),
);
final initialConfigProvider = Provider<KeyboardConfig>(
  (ref) => const KeyboardConfig(),
);

/// Counts failed saves, so the screen can say so.
final saveErrorProvider = NotifierProvider<SaveErrors, int>(SaveErrors.new);

class SaveErrors extends Notifier<int> {
  @override
  int build() => 0;

  void report() => state++;
}

final configProvider = NotifierProvider<ConfigController, KeyboardConfig>(
  ConfigController.new,
);

class ConfigController extends Notifier<KeyboardConfig> {
  @override
  KeyboardConfig build() => ref.watch(initialConfigProvider);

  Future<void> change(
    KeyboardConfig Function(KeyboardConfig config) edit,
  ) async {
    state = edit(state);
    try {
      await ref.read(storeProvider).write(state);
    } on FileSystemException {
      ref.read(saveErrorProvider.notifier).report();
    }
  }

  Future<void> cleanPhotos() async {
    try {
      await ref.read(storeProvider).removeUnusedPhotos({
        for (final theme in state.custom) ?theme.photo,
      });
    } on FileSystemException {
      // A leftover photo only takes up space.
    }
  }
}
