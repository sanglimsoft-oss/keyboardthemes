import 'dart:io';

import 'package:flutter/material.dart';
import 'package:keyboardthemes_core/keyboardthemes_core.dart';

/// A picture of the keyboard in a theme. Colors and sizes come from the theme.
class KeyboardPreview extends StatelessWidget {
  const KeyboardPreview({
    super.key,
    required this.theme,
    this.photo,
    this.korean = false,
    this.numberRow = false,
  });

  final KeyboardTheme theme;
  final File? photo;
  final bool korean;
  final bool numberRow;

  static const _width = 360.0;

  @override
  Widget build(BuildContext context) {
    final rows = [
      if (numberRow) '1234567890',
      if (korean) ...[
        'ㅂㅈㄷㄱㅅㅛㅕㅑㅐㅔ',
        'ㅁㄴㅇㄹㅎㅗㅓㅏㅣ',
        '⇧ㅋㅌㅊㅍㅠㅜㅡ⌫',
      ] else ...[
        'qwertyuiop',
        'asdfghjkl',
        '⇧zxcvbnm⌫',
      ],
    ];
    final file = photo;
    return ExcludeSemantics(
      child: MediaQuery.withNoTextScaling(
        child: FittedBox(
          child: Directionality(
            textDirection: TextDirection.ltr,
            child: Container(
              width: _width,
              padding: const EdgeInsets.all(3),
              decoration: BoxDecoration(
                color: Color(theme.background),
                image: file != null && file.existsSync()
                    ? DecorationImage(image: FileImage(file), fit: BoxFit.cover)
                    : null,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  for (final row in rows)
                    _row(context, [
                      for (final rune in row.runes) String.fromCharCode(rune),
                    ]),
                  _row(context, const ['?123', 'EN', ',', ' ', '.', '⏎']),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _row(BuildContext context, List<String> labels) => SizedBox(
    height: 44 * theme.heightScale,
    child: Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        for (final label in labels)
          SizedBox(
            width:
                (_width - 6) /
                (labels.length > 6 ? 10 : 11) *
                switch (label) {
                  '⇧' || '⌫' => 1.5,
                  '?123' => 1.5,
                  'EN' => 1.2,
                  ' ' => 4.5,
                  '⏎' => 1.8,
                  _ => 1,
                },
            height: double.infinity,
            child: _key(context, label),
          ),
      ],
    ),
  );

  Widget _key(BuildContext context, String label) {
    final enter = label == '⏎';
    final letter = label.length == 1 && !'⇧⌫⏎'.contains(label);
    final color = enter
        ? theme.accent
        : letter
        ? theme.key
        : theme.specialKey;
    final flat = theme.shape == KeyShape.borderless && !enter;
    final radius = switch (theme.shape) {
      KeyShape.square => 0.0,
      KeyShape.pill => 100.0,
      _ => theme.radius,
    };
    return Container(
      margin: EdgeInsets.all(theme.gap / 2),
      alignment: Alignment.center,
      decoration: flat
          ? null
          : BoxDecoration(
              color: Color(color).withValues(alpha: theme.keyOpacity),
              borderRadius: BorderRadius.circular(radius),
              boxShadow: [
                if (theme.shadow > 0)
                  BoxShadow(
                    color: Color(theme.shadowColor),
                    offset: Offset(0, theme.shadow),
                  ),
              ],
            ),
      child: Transform.scale(
        scale: theme.fontScale,
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: _face(
            context,
            label,
            Color(enter ? theme.accentText : theme.text),
          ),
        ),
      ),
    );
  }

  // Icons, because not every font has the shift, delete and enter symbols.
  Widget _face(BuildContext context, String label, Color color) {
    final icon = switch (label) {
      '⇧' => Icons.arrow_upward,
      '⌫' => Icons.backspace_outlined,
      '⏎' => Icons.keyboard_return,
      _ => null,
    };
    return icon != null
        ? Icon(icon, size: 18, color: color)
        : Text(
            label,
            style: Theme.of(context).textTheme.titleMedium
                ?.copyWith(color: color),
          );
  }
}
