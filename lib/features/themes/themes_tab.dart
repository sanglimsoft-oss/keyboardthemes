import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:keyboardthemes_core/keyboardthemes_core.dart';
import 'package:sanglimsoft_design/sanglimsoft_design.dart';

import '../../core/tr.dart';
import '../../data/config_controller.dart';
import 'keyboard_preview.dart';
import 'theme_editor_page.dart';

/// Opens the editor on a new theme that starts as a copy of [theme].
Future<void> _copy(BuildContext context, KeyboardTheme theme) {
  final name = context.tr(theme.nameEn, theme.nameKo);
  return _edit(
    context,
    theme.copyWith(
      id: 'custom_${DateTime.now().microsecondsSinceEpoch}',
      nameEn: 'My $name',
      nameKo: '내 $name',
    ),
  );
}

Future<void> _edit(BuildContext context, KeyboardTheme theme) => Navigator.of(
  context,
).push(MaterialPageRoute<void>(builder: (_) => ThemeEditorPage(theme: theme)));

File? _photoFile(WidgetRef ref, KeyboardTheme theme) {
  final photo = theme.photo;
  return photo == null ? null : ref.read(storeProvider).photoFile(photo);
}

/// The themes as tiles, with the chosen one shown as a keyboard.
class ThemesTab extends ConsumerWidget {
  const ThemesTab({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final config = ref.watch(configProvider);
    final themes = [...config.custom, ...presetThemes];
    final chosen = config.theme;
    void create() => _copy(context, chosen);
    return LayoutBuilder(
      builder: (context, box) => Column(
        children: [
          Expanded(
            child: GridView.builder(
              padding: const EdgeInsets.all(SlGap.m),
              gridDelegate: SliverGridDelegateWithMaxCrossAxisExtent(
                maxCrossAxisExtent: 220,
                mainAxisExtent: 72 + MediaQuery.textScalerOf(context).scale(40),
                mainAxisSpacing: SlGap.s,
                crossAxisSpacing: SlGap.s,
              ),
              itemCount: themes.length,
              itemBuilder: (context, i) =>
                  _ThemeTile(theme: themes[i], own: i < config.custom.length),
            ),
          ),
          // Short screens leave the room to the tiles.
          if (box.maxHeight >= 440) ...[
            FilterChip(
              label: Text(context.tr('Number row', '숫자 줄')),
              selected: config.numberRow,
              onSelected: (v) => ref
                  .read(configProvider.notifier)
                  .change((c) => c.copyWith(numberRow: v)),
            ),
            ConstrainedBox(
              constraints: BoxConstraints(maxHeight: box.maxHeight * 0.3),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: SlGap.m),
                child: ClipRRect(
                  borderRadius: slCorners,
                  child: KeyboardPreview(
                    theme: chosen,
                    photo: _photoFile(ref, chosen),
                    numberRow: config.numberRow,
                  ),
                ),
              ),
            ),
          ],
          ActionDock(
            action: ActionDot(
              icon: Icons.add,
              tooltip: context.tr('New theme', '새 테마'),
              onPressed: create,
            ),
            title: context.tr('New theme', '새 테마'),
            caption: context.tr(
              'Starts from ${chosen.nameEn}',
              '${chosen.nameKo}에서 시작',
            ),
            onTap: create,
          ),
        ],
      ),
    );
  }
}

class _ThemeTile extends ConsumerWidget {
  const _ThemeTile({required this.theme, required this.own});

  final KeyboardTheme theme;
  final bool own;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final selected = ref.watch(
      configProvider.select((c) => c.theme.id == theme.id),
    );
    final controller = ref.read(configProvider.notifier);
    final name = context.tr(theme.nameEn, theme.nameKo);
    final colors = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    final foreground = selected ? colors.onPrimary : colors.onSurface;
    final file = _photoFile(ref, theme);
    return Semantics(
      button: true,
      selected: selected,
      child: Material(
        color: selected ? colors.primary : colors.surfaceContainer,
        borderRadius: slCorners,
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: () => controller.change((c) => c.copyWith(selected: theme.id)),
          child: Column(
            children: [
              Expanded(
                child: Container(
                  margin: const EdgeInsets.fromLTRB(
                    SlGap.s,
                    SlGap.s,
                    SlGap.s,
                    0,
                  ),
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: Color(theme.background),
                    borderRadius: slCorners,
                    image: file != null && file.existsSync()
                        ? DecorationImage(
                            image: ResizeImage(FileImage(file), width: 480),
                            fit: BoxFit.cover,
                          )
                        : null,
                  ),
                  // A sample key in the theme's own colors.
                  child: ExcludeSemantics(
                    child: MediaQuery.withNoTextScaling(
                      child: ColoredBox(
                        color: Color(theme.key),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: SlGap.m,
                            vertical: SlGap.xs,
                          ),
                          child: Text(
                            context.tr('Aa', '가'),
                            style: text.titleMedium?.copyWith(
                              color: Color(theme.text),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              Row(
                children: [
                  const SizedBox(width: SlGap.m),
                  Expanded(
                    child: Text(
                      name,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: text.bodyMedium?.copyWith(
                        color: foreground,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  PopupMenuButton<String>(
                    iconColor: foreground,
                    onSelected: (action) async {
                      switch (action) {
                        case 'delete':
                          await controller.change(
                            (c) => c.removeTheme(theme.id),
                          );
                          await controller.cleanPhotos();
                        case 'edit':
                          await _edit(context, theme);
                        default:
                          await _copy(context, theme);
                      }
                    },
                    itemBuilder: (context) => [
                      PopupMenuItem(
                        value: 'copy',
                        child: Text(context.tr('Make my own', '복사해서 만들기')),
                      ),
                      if (own) ...[
                        PopupMenuItem(
                          value: 'edit',
                          child: Text(context.tr('Edit', '편집')),
                        ),
                        PopupMenuItem(
                          value: 'delete',
                          child: Text(context.tr('Delete', '삭제')),
                        ),
                      ],
                    ],
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
