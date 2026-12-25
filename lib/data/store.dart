import 'dart:convert';
import 'dart:io';

import 'package:keyboardthemes_core/keyboardthemes_core.dart';

/// Where the settings the keyboard reads are written.
abstract class ConfigStore {
  Future<KeyboardConfig> load();
  Future<void> write(KeyboardConfig config);

  /// The background photo, or null when this store keeps no files.
  File? photoFile(String name);

  /// Copies a picked photo next to the settings and returns its new name.
  Future<String?> addPhoto(String path);

  /// Deletes photos no theme uses any more.
  Future<void> removeUnusedPhotos(Set<String> used);
}

/// Keeps the data in memory, for tests.
class MemoryStore implements ConfigStore {
  String? contents;

  @override
  Future<KeyboardConfig> load() async => contents == null
      ? const KeyboardConfig()
      : KeyboardConfig.fromJson(jsonDecode(contents!));

  @override
  Future<void> write(KeyboardConfig config) async =>
      contents = jsonEncode(config.toJson());

  @override
  File? photoFile(String name) => null;

  @override
  Future<String?> addPhoto(String path) async => null;

  @override
  Future<void> removeUnusedPhotos(Set<String> used) async {}
}

/// Keeps the data in one JSON file. Writes run one after another and replace
/// the file in one step, so the keyboard never reads half a file.
class FileStore implements ConfigStore {
  FileStore(this.directory);

  final String directory;
  Future<void> _last = Future.value();

  static const _photoPrefix = 'background_';

  File get _file => File('$directory/keyboard.json');

  /// Reads the saved data. A file that cannot be fully read is copied aside
  /// before anything overwrites it.
  @override
  Future<KeyboardConfig> load() async {
    final file = _file;
    if (!await file.exists()) return const KeyboardConfig();
    var broken = false;
    var config = const KeyboardConfig();
    try {
      config = KeyboardConfig.fromJson(
        jsonDecode(await file.readAsString()),
        onBroken: () => broken = true,
      );
    } on FormatException {
      broken = true;
    } on FileSystemException {
      broken = true;
    }
    if (broken) {
      try {
        await file.copy('${file.path}.broken');
      } on FileSystemException {
        // The app must still start when the copy cannot be made.
      }
    }
    return config;
  }

  @override
  Future<void> write(KeyboardConfig config) {
    final contents = jsonEncode(config.toJson());
    final next = _last.catchError((Object _) {}).then((_) async {
      final temp = File('${_file.path}.tmp');
      await temp.writeAsString(contents, flush: true);
      await temp.rename(_file.path);
    });
    _last = next;
    return next;
  }

  @override
  File? photoFile(String name) => File('$directory/$name');

  @override
  Future<String?> addPhoto(String path) async {
    final name = '$_photoPrefix${DateTime.now().microsecondsSinceEpoch}.jpg';
    await File(path).copy('$directory/$name');
    return name;
  }

  @override
  Future<void> removeUnusedPhotos(Set<String> used) async {
    await for (final entry in Directory(directory).list()) {
      final name = entry.uri.pathSegments.last;
      if (entry is File &&
          name.startsWith(_photoPrefix) &&
          !used.contains(name)) {
        await entry.delete();
      }
    }
  }
}
