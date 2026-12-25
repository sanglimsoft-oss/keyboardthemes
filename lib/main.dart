import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'app.dart';
import 'data/config_controller.dart';
import 'data/platform.dart';
import 'data/store.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  const platform = ChannelPlatform();
  final directory = await platform.sharedDirectory();
  final store = directory == null ? MemoryStore() : FileStore(directory);
  final config = await store.load();
  runApp(
    ProviderScope(
      overrides: [
        platformProvider.overrideWithValue(platform),
        storeProvider.overrideWithValue(store),
        initialConfigProvider.overrideWithValue(config),
      ],
      child: const App(),
    ),
  );
}
