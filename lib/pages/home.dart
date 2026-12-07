import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:syncards/pages/drill.dart';
import 'package:syncards/pages/lesson.dart';
import 'package:syncards/pages/drills/language_select.dart';
import 'package:syncards/pages/settings.dart';
import 'package:syncards/utils/route.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreen();
}

class _HomeScreen extends State<HomeScreen> {
  Key _key = UniqueKey();
  int page = 0;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('SynCards')),
      body: switch (page) {
        0 => DrillsScreen(key: _key),
        1 => const LessonSelect(),
        2 => const SettingsScreen(),
        _ => DrillsScreen(key: _key),
      },
      floatingActionButton: (page == 0)
          ? FloatingActionButton(
              onPressed: () async {
                final comp = Completer<void>();
                pagePush(context, (context) => LanguageSelect(comp: comp));
                await comp.future;
                _key = UniqueKey();
                setState(() => {});
              },
              child: const Icon(Icons.add),
            )
          : null,
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: page,
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.home), label: 'Home'),
          BottomNavigationBarItem(
            icon: Icon(Icons.edit_document),
            label: 'Lessons',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.settings),
            label: 'Settings',
          ),
        ],
        onTap: (v) => setState(() => page = v),
      ),
    );
  }
}
