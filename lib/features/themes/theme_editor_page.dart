import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:keyboardthemes_core/keyboardthemes_core.dart';

import '../../core/tr.dart';
import '../../data/config_controller.dart';
import 'color_dialog.dart';
import 'keyboard_preview.dart';

class ThemeEditorPage extends ConsumerStatefulWidget {
  const ThemeEditorPage({super.key, required this.theme});

  /// A theme of the user's own; saving adds or replaces it by id.
  final KeyboardTheme theme;

  @override
  ConsumerState<ThemeEditorPage> createState() => _ThemeEditorPageState();
}

class _ThemeEditorPageState extends ConsumerState<ThemeEditorPage> {
  late KeyboardTheme _theme = widget.theme;
  late final _name = TextEditingController(
    text: context.tr(widget.theme.nameEn, widget.theme.nameKo),
  );
  late final ConfigController _controller;
  var _korean = false;

  @override
  void initState() {
    super.initState();
    _controller = ref.read(configProvider.notifier);
  }

  @override
  void dispose() {
    _name.dispose();
    // Drops photos picked here but not kept.
    _controller.cleanPhotos();
    super.dispose();
  }

  void _set(KeyboardTheme theme) => setState(() => _theme = theme);

  Future<void> _save() async {
    final name = _name.text.trim();
    final theme = name.isEmpty
        ? _theme
        : _theme.copyWith(nameEn: name, nameKo: name);
    final navigator = Navigator.of(context);
    await _controller.change((c) => c.saveTheme(theme));
    navigator.pop();
  }

  Future<void> _pickPhoto() async {
    final messenger = ScaffoldMessenger.of(context);
    final failed = context.tr('Could not open the photo.', '사진을 열지 못했습니다.');
    try {
      final path = await ref.read(platformProvider).pickPhoto();
      if (path == null) return;
      final name = await ref.read(storeProvider).addPhoto(path);
      if (name != null && mounted) {
        _set(
          _theme.copyWith(
            photo: name,
            // Let the photo show through the keys.
            keyOpacity: _theme.keyOpacity == 1 ? 0.8 : null,
          ),
        );
      }
    } on PlatformException {
      messenger.showSnackBar(SnackBar(content: Text(failed)));
    } on FileSystemException {
      messenger.showSnackBar(SnackBar(content: Text(failed)));
    }
  }

  Widget _slider(
    String label,
    double value,
    double min,
    double max,
    ValueChanged<double> onChanged,
  ) => ListTile(
    title: Text(label),
    subtitle: Slider(
      value: value.clamp(min, max),
      min: min,
      max: max,
      label: value.toStringAsFixed(1),
      onChanged: onChanged,
    ),
  );

  Widget _color(String label, int value, ValueChanged<int> onChanged) =>
      ListTile(
        title: Text(label),
        trailing: CircleAvatar(backgroundColor: Color(value)),
        onTap: () async {
          final picked = await showColorDialog(context, value);
          if (picked != null && mounted) onChanged(picked);
        },
      );

  @override
  Widget build(BuildContext context) {
    final photo = _theme.photo;
    return Scaffold(
      appBar: AppBar(
        title: Text(context.tr('Edit theme', '테마 편집')),
        actions: [
          TextButton(onPressed: _save, child: Text(context.tr('Save', '저장'))),
        ],
      ),
      body: Column(
        children: [
          ConstrainedBox(
            constraints: BoxConstraints(
              maxHeight: MediaQuery.sizeOf(context).height * 0.34,
            ),
            child: KeyboardPreview(
              theme: _theme,
              korean: _korean,
              photo: photo == null
                  ? null
                  : ref.read(storeProvider).photoFile(photo),
            ),
          ),
          Expanded(
            child: ListView(
              children: [
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: TextField(
                    controller: _name,
                    maxLength: 30,
                    decoration: InputDecoration(
                      labelText: context.tr('Name', '이름'),
                    ),
                  ),
                ),
                SwitchListTile(
                  title: Text(context.tr('Preview in Korean', '한글 자판으로 보기')),
                  value: _korean,
                  onChanged: (v) => setState(() => _korean = v),
                ),
                ListTile(
                  title: Text(context.tr('Key shape', '키 모양')),
                  subtitle: Wrap(
                    spacing: 8,
                    children: [
                      for (final (shape, label) in [
                        (KeyShape.rounded, context.tr('Rounded', '둥근 모서리')),
                        (KeyShape.square, context.tr('Square', '사각')),
                        (KeyShape.pill, context.tr('Pill', '알약')),
                        (
                          KeyShape.borderless,
                          context.tr('Borderless', '테두리 없음'),
                        ),
                      ])
                        ChoiceChip(
                          label: Text(label),
                          selected: _theme.shape == shape,
                          onSelected: (_) =>
                              _set(_theme.copyWith(shape: shape)),
                        ),
                    ],
                  ),
                ),
                _slider(
                  context.tr('Corner size', '모서리 둥글기'),
                  _theme.radius,
                  0,
                  KeyboardTheme.maxRadius,
                  (v) => _set(_theme.copyWith(radius: v)),
                ),
                _slider(
                  context.tr('Key spacing', '키 간격'),
                  _theme.gap,
                  0,
                  KeyboardTheme.maxGap,
                  (v) => _set(_theme.copyWith(gap: v)),
                ),
                _slider(
                  context.tr('Shadow', '그림자'),
                  _theme.shadow,
                  0,
                  KeyboardTheme.maxShadow,
                  (v) => _set(_theme.copyWith(shadow: v)),
                ),
                _slider(
                  context.tr('Keyboard height', '자판 높이'),
                  _theme.heightScale,
                  KeyboardTheme.minHeightScale,
                  KeyboardTheme.maxHeightScale,
                  (v) => _set(_theme.copyWith(heightScale: v)),
                ),
                _slider(
                  context.tr('Letter size', '글꼴 크기'),
                  _theme.fontScale,
                  KeyboardTheme.minFontScale,
                  KeyboardTheme.maxFontScale,
                  (v) => _set(_theme.copyWith(fontScale: v)),
                ),
                _slider(
                  context.tr('Key opacity', '키 불투명도'),
                  _theme.keyOpacity,
                  KeyboardTheme.minKeyOpacity,
                  1,
                  (v) => _set(_theme.copyWith(keyOpacity: v)),
                ),
                ListTile(
                  leading: const Icon(Icons.photo_outlined),
                  title: Text(context.tr('Background photo', '배경 사진')),
                  onTap: _pickPhoto,
                  trailing: photo == null
                      ? null
                      : IconButton(
                          tooltip: context.tr('Remove photo', '사진 빼기'),
                          icon: const Icon(Icons.close),
                          onPressed: () =>
                              _set(_theme.copyWith(removePhoto: true)),
                        ),
                ),
                _color(
                  context.tr('Background', '배경'),
                  _theme.background,
                  (v) => _set(_theme.copyWith(background: v)),
                ),
                _color(
                  context.tr('Letter keys', '글자 키'),
                  _theme.key,
                  (v) => _set(_theme.copyWith(key: v)),
                ),
                _color(
                  context.tr('Function keys', '기능 키'),
                  _theme.specialKey,
                  (v) => _set(_theme.copyWith(specialKey: v)),
                ),
                _color(
                  context.tr('Letters', '글자색'),
                  _theme.text,
                  (v) => _set(_theme.copyWith(text: v)),
                ),
                _color(
                  context.tr('Accent', '강조색'),
                  _theme.accent,
                  (v) => _set(_theme.copyWith(accent: v)),
                ),
                _color(
                  context.tr('Letters on accent', '강조색 위 글자색'),
                  _theme.accentText,
                  (v) => _set(_theme.copyWith(accentText: v)),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
