import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:keyboardthemes_core/keyboardthemes_core.dart';
import 'package:sanglimsoft_design/sanglimsoft_design.dart';

import '../../core/tr.dart';
import '../../data/config_controller.dart';

class PhrasesTab extends ConsumerWidget {
  const PhrasesTab({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final phrases = ref.watch(configProvider.select((c) => c.phrases));
    final controller = ref.read(configProvider.notifier);
    final add = phrases.length >= KeyboardConfig.maxPhrases
        ? null
        : () => _edit(context, ref, null);
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(16),
          child: Text(
            context.tr(
              'Saved phrases appear above the keyboard. They are hidden on password fields. Do not store passwords here.',
              '저장한 문구는 자판 위에 나타나고 비밀번호 칸에서는 숨겨집니다. 비밀번호는 저장하지 마세요.',
            ),
          ),
        ),
        Expanded(
          child: ReorderableListView.builder(
            itemCount: phrases.length,
            onReorderItem: (from, to) =>
                controller.change((c) => c.movePhrase(from, to)),
            itemBuilder: (context, i) => ListTile(
              key: ValueKey('$i ${phrases[i]}'),
              title: Text(
                phrases[i],
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
              onTap: () => _edit(context, ref, i),
              leading: IconButton(
                tooltip: context.tr('Delete', '삭제'),
                icon: const Icon(Icons.delete_outline),
                onPressed: () => controller.change((c) => c.removePhrase(i)),
              ),
            ),
          ),
        ),
        ActionDock(
          action: ActionDot(
            icon: Icons.add,
            tooltip: context.tr('Add phrase', '문구 추가'),
            onPressed: add,
          ),
          title: context.tr('Add phrase', '문구 추가'),
          caption: '${phrases.length} / ${KeyboardConfig.maxPhrases}',
          onTap: add,
        ),
      ],
    );
  }

  Future<void> _edit(BuildContext context, WidgetRef ref, int? index) async {
    final controller = ref.read(configProvider.notifier);
    final initial = index == null
        ? ''
        : ref.read(configProvider).phrases[index];
    final text = await showDialog<String>(
      context: context,
      builder: (_) => _PhraseDialog(initial),
    );
    if (text == null) return;
    await controller.change(
      (c) => index == null ? c.addPhrase(text) : c.setPhrase(index, text),
    );
  }
}

class _PhraseDialog extends StatefulWidget {
  const _PhraseDialog(this.initial);

  final String initial;

  @override
  State<_PhraseDialog> createState() => _PhraseDialogState();
}

class _PhraseDialogState extends State<_PhraseDialog> {
  late final _text = TextEditingController(text: widget.initial);

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
    scrollable: true,
    title: Text(context.tr('Quick phrase', '빠른 문구')),
    content: TextField(
      controller: _text,
      autofocus: true,
      minLines: 1,
      maxLines: 4,
      maxLength: KeyboardConfig.maxPhraseLength,
    ),
    actions: [
      TextButton(
        onPressed: () => Navigator.pop(context),
        child: Text(context.tr('Cancel', '취소')),
      ),
      TextButton(
        onPressed: () => Navigator.pop(context, _text.text),
        child: Text(context.tr('Save', '저장')),
      ),
    ],
  );
}
