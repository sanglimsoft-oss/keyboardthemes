import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:keyboardthemes_core/keyboardthemes_core.dart';

import '../../core/tr.dart';
import '../../data/config_controller.dart';
import 'keyboard_preview.dart';
import 'theme_editor_page.dart';

class ThemesTab extends ConsumerWidget {
  const ThemesTab({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final config = ref.watch(configProvider);
    final themes = [...config.custom, ...presetThemes];
    return ListView.builder(
      padding: const EdgeInsets.all(12),
      itemCount: themes.length,
      itemBuilder: (context, i) =>
          _ThemeCard(theme: themes[i], own: i < config.custom.length),
    );
  }
}

class _ThemeCard extends ConsumerWidget {
  const _ThemeCard({required this.theme, required this.own});

  final KeyboardTheme theme;
  final bool own;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final selected = ref.watch(
      configProvider.select((c) => c.theme.id == theme.id),
    );
    final controller = ref.read(configProvider.notifier);
    final name = context.tr(theme.nameEn, theme.nameKo);
    final photo = theme.photo;
    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => controller.change((c) => c.copyWith(selected: theme.id)),
        child: Column(
          children: [
            ListTile(
              selected: selected,
              leading: Icon(
                selected
                    ? Icons.check_circle
                    : Icons.radio_button_unchecked_outlined,
              ),
              title: Text(name, maxLines: 2, overflow: TextOverflow.ellipsis),
              trailing: PopupMenuButton<String>(
                onSelected: (action) async {
                  if (action == 'delete') {
                    await controller.change((c) => c.removeTheme(theme.id));
                    await controller.cleanPhotos();
                    return;
                  }
                  final draft = action == 'edit'
                      ? theme
                      : theme.copyWith(
                          id: 'custom_${DateTime.now().microsecondsSinceEpoch}',
                          nameEn: 'My $name',
                          nameKo: '내 $name',
                        );
                  await Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => ThemeEditorPage(theme: draft),
                    ),
                  );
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
            ),
            SizedBox(
              width: double.infinity,
              child: KeyboardPreview(
                theme: theme,
                photo: photo == null
                    ? null
                    : ref.read(storeProvider).photoFile(photo),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
