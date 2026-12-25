import 'package:flutter/material.dart';

import '../../core/tr.dart';

/// Picks an opaque color by hue, saturation and brightness.
Future<int?> showColorDialog(BuildContext context, int initial) {
  var color = HSVColor.fromColor(Color(initial));
  return showDialog<int>(
    context: context,
    builder: (context) => StatefulBuilder(
      builder: (context, setState) {
        Widget slider(
          String label,
          double value,
          double max,
          HSVColor Function(double) apply,
        ) => Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(label),
            Slider(
              value: value,
              max: max,
              onChanged: (v) => setState(() => color = apply(v)),
            ),
          ],
        );
        return AlertDialog(
          scrollable: true,
          title: Text(context.tr('Color', '색')),
          content: SizedBox(
            width: 320,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                ColoredBox(
                  color: color.toColor(),
                  child: const SizedBox(height: 48),
                ),
                const SizedBox(height: 12),
                slider(context.tr('Hue', '색상'), color.hue, 360, color.withHue),
                slider(
                  context.tr('Saturation', '채도'),
                  color.saturation,
                  1,
                  color.withSaturation,
                ),
                slider(
                  context.tr('Brightness', '밝기'),
                  color.value,
                  1,
                  color.withValue,
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text(context.tr('Cancel', '취소')),
            ),
            TextButton(
              onPressed: () =>
                  Navigator.pop(context, color.toColor().toARGB32()),
              child: Text(context.tr('OK', '확인')),
            ),
          ],
        );
      },
    ),
  );
}
