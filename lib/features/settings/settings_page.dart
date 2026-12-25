import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sanglimsoft_design/sanglimsoft_design.dart';

import '../../core/app_info.dart';
import '../../data/config_controller.dart';

class SettingsPage extends ConsumerWidget {
  const SettingsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final korean = Localizations.localeOf(context).languageCode == 'ko';
    String t(String en, String ko) => korean ? ko : en;
    final name = t(AppInfo.nameEn, AppInfo.nameKo);
    return Scaffold(
      appBar: AppBar(title: Text(t('Settings', '설정'))),
      body: ListView(
        children: [
          SwitchListTile(
            title: Text(t('Number row', '숫자 줄')),
            value: ref.watch(configProvider.select((c) => c.numberRow)),
            onChanged: (v) => ref
                .read(configProvider.notifier)
                .change((c) => c.copyWith(numberRow: v)),
          ),
          SwitchListTile(
            title: Text(t('Key preview', '키 미리보기')),
            subtitle: Text(
              t('Always off on password fields', '비밀번호 칸에서는 항상 꺼짐'),
            ),
            value: ref.watch(configProvider.select((c) => c.keyPreview)),
            onChanged: (v) => ref
                .read(configProvider.notifier)
                .change((c) => c.copyWith(keyPreview: v)),
          ),
          SwitchListTile(
            title: Text(t('Start in Korean', '한글 자판으로 시작')),
            value: ref.watch(configProvider.select((c) => c.startKorean)),
            onChanged: (v) => ref
                .read(configProvider.notifier)
                .change((c) => c.copyWith(startKorean: v)),
          ),
          const Divider(),
          AboutTiles(
            appName: name,
            sourceUrl: AppInfo.sourceUrl,
            organizationUrl: AppInfo.organizationUrl,
            supportEmail: AppInfo.supportEmail,
          ),
        ],
      ),
    );
  }
}
