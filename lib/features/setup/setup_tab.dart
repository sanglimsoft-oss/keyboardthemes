import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/tr.dart';
import '../../data/config_controller.dart';
import '../../data/platform.dart';

/// How to turn the keyboard on, and a place to try it.
class SetupTab extends ConsumerStatefulWidget {
  const SetupTab({super.key});

  @override
  ConsumerState<SetupTab> createState() => _SetupTabState();
}

class _SetupTabState extends ConsumerState<SetupTab> {
  late final AppLifecycleListener _lifecycle;
  KeyboardStatus? _status;

  @override
  void initState() {
    super.initState();
    _lifecycle = AppLifecycleListener(onResume: _refresh);
    _refresh();
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    super.dispose();
  }

  Future<void> _refresh() async {
    final status = await ref.read(platformProvider).status();
    if (mounted) setState(() => _status = status);
  }

  Widget _step(int number, String text, {bool done = false}) => ListTile(
    leading: CircleAvatar(
      child: done ? const Icon(Icons.check) : Text('$number'),
    ),
    title: Text(text),
  );

  @override
  Widget build(BuildContext context) {
    final ios = defaultTargetPlatform == TargetPlatform.iOS;
    final platform = ref.read(platformProvider);
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        if (ios) ...[
          _step(
            1,
            context.tr(
              'Open Settings, then General › Keyboard › Keyboards › Add New Keyboard.',
              '설정 앱에서 일반 › 키보드 › 키보드 › 새로운 키보드 추가를 엽니다.',
            ),
          ),
          _step(
            2,
            context.tr(
              'Choose Keyboard Themes. Full Access is not needed.',
              '「키보드 테마」를 고릅니다. 「전체 접근」은 필요 없습니다.',
            ),
          ),
          _step(
            3,
            context.tr(
              'While typing, hold the globe key to switch to it.',
              '입력할 때 지구본 키를 길게 눌러 바꿉니다.',
            ),
          ),
          FilledButton(
            onPressed: platform.openSettings,
            child: Text(context.tr('Open Settings', '설정 열기')),
          ),
        ] else ...[
          _step(
            1,
            context.tr(
              'Turn on Keyboard Themes in the system keyboard list.',
              '시스템 키보드 목록에서 「키보드 테마」를 켭니다.',
            ),
            done: _status?.enabled ?? false,
          ),
          FilledButton(
            onPressed: platform.openSettings,
            child: Text(context.tr('Open keyboard settings', '키보드 설정 열기')),
          ),
          _step(
            2,
            context.tr('Choose it as the current keyboard.', '사용할 키보드로 고릅니다.'),
            done: _status?.selected ?? false,
          ),
          FilledButton(
            onPressed: () async {
              await platform.showPicker();
              await _refresh();
            },
            child: Text(context.tr('Choose keyboard', '키보드 고르기')),
          ),
        ],
        const SizedBox(height: 24),
        Text(
          context.tr(
            'The keyboard does not save, record or send what you type. It has no autocomplete or learning. The system may show a general warning when you turn on any keyboard.',
            '키보드는 입력한 내용을 저장·기록·전송하지 않습니다. 자동완성과 학습 기능이 없습니다. 어떤 키보드든 켤 때 시스템이 일반 경고를 띄울 수 있습니다.',
          ),
        ),
        const SizedBox(height: 24),
        TextField(
          autocorrect: false,
          enableSuggestions: false,
          decoration: InputDecoration(
            labelText: context.tr('Try typing here', '여기에 입력해 보기'),
          ),
        ),
        const SizedBox(height: 12),
        TextField(
          obscureText: true,
          autocorrect: false,
          enableSuggestions: false,
          decoration: InputDecoration(
            labelText: context.tr('Password field test', '비밀번호 칸 시험'),
          ),
        ),
      ],
    );
  }
}
