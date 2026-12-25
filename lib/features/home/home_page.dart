import 'package:flutter/material.dart';

import '../../core/app_info.dart';
import '../../core/tr.dart';
import '../phrases/phrases_tab.dart';
import '../settings/settings_page.dart';
import '../setup/setup_tab.dart';
import '../themes/themes_tab.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  var _tab = 0;

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: Text(context.tr(AppInfo.nameEn, AppInfo.nameKo)),
      actions: [
        IconButton(
          tooltip: context.tr('Settings', '설정'),
          icon: const Icon(Icons.settings_outlined),
          onPressed: () => Navigator.of(
            context,
          ).push(MaterialPageRoute<void>(builder: (_) => const SettingsPage())),
        ),
      ],
    ),
    body: switch (_tab) {
      0 => const ThemesTab(),
      1 => const PhrasesTab(),
      _ => const SetupTab(),
    },
    bottomNavigationBar: NavigationBar(
      selectedIndex: _tab,
      onDestinationSelected: (i) => setState(() => _tab = i),
      destinations: [
        NavigationDestination(
          icon: const Icon(Icons.palette_outlined),
          label: context.tr('Themes', '테마'),
        ),
        NavigationDestination(
          icon: const Icon(Icons.short_text),
          label: context.tr('Phrases', '빠른 문구'),
        ),
        NavigationDestination(
          icon: const Icon(Icons.keyboard_outlined),
          label: context.tr('Set up', '켜기'),
        ),
      ],
    ),
  );
}
