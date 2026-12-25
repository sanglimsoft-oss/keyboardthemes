import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';

typedef KeyboardStatus = ({bool enabled, bool selected});

/// What the app needs from the phone.
abstract class KeyboardPlatform {
  /// The folder both the app and the keyboard can read.
  Future<String?> sharedDirectory();

  /// Null where the system does not tell.
  Future<KeyboardStatus?> status();

  Future<void> openSettings();

  Future<void> showPicker();

  /// Path of the photo picked in the system picker, or null.
  Future<String?> pickPhoto();
}

class ChannelPlatform implements KeyboardPlatform {
  const ChannelPlatform();

  static const _channel = MethodChannel('app.keyboardthemes/platform');

  @override
  Future<String?> sharedDirectory() =>
      _channel.invokeMethod<String>('sharedDirectory');

  @override
  Future<KeyboardStatus?> status() async {
    final map = await _channel.invokeMapMethod<String, bool>('status');
    if (map == null) return null;
    return (
      enabled: map['enabled'] ?? false,
      selected: map['selected'] ?? false,
    );
  }

  @override
  Future<void> openSettings() => _channel.invokeMethod<void>('openSettings');

  @override
  Future<void> showPicker() => _channel.invokeMethod<void>('showPicker');

  @override
  Future<String?> pickPhoto() async {
    // Scaled down so the keyboard can hold it in its small memory budget.
    final file = await ImagePicker().pickImage(
      source: ImageSource.gallery,
      maxWidth: 1200,
      maxHeight: 1200,
      imageQuality: 85,
      requestFullMetadata: false,
    );
    return file?.path;
  }
}
