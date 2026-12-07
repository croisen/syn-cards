import 'package:material_ui/material_ui.dart';
import 'package:syncards/rust/api.dart';
import 'package:syncards/rust/api/java.dart';
import 'package:syncards/rust/api/rust.dart';
import 'package:syncards/rust/api/sql.dart';
import 'package:syncards/pages/lessons/java/mod.dart';
import 'package:syncards/pages/lessons/rust/mod.dart';
import 'package:syncards/pages/lessons/sql/mod.dart';
import 'package:syncards/utils/fonticons/devicon.dart';
import 'package:syncards/utils/route.dart';

class LessonSelect extends StatelessWidget {
  const LessonSelect({super.key});

  @override
  Widget build(BuildContext context) {
    return ListView(
      children: [
        const SizedBox(height: 8),
        const Padding(
          padding: EdgeInsets.fromLTRB(16, 12, 16, 8),
          child: Text(
            'Select a language to view lessons',
            style: TextStyle(color: Colors.grey),
          ),
        ),
        ListTile(
          leading: const Icon(DevIcons.rustOriginal),
          title: const Text('Rust'),
          subtitle: const Text('Available'),
          trailing: const Icon(Icons.chevron_right),
          onTap: () =>
              pagePush(context, (context) => LessonScreen(lang: .rust)),
        ),
        const Divider(),
        ListTile(
          leading: const Icon(DevIcons.sqlitePlain),
          title: const Text('SQL'),
          subtitle: const Text('Available'),
          trailing: const Icon(Icons.chevron_right),
          onTap: () => pagePush(context, (context) => LessonScreen(lang: .sql)),
        ),
        const Divider(),
        ListTile(
          leading: const Icon(DevIcons.javaPlain),
          title: const Text('Java'),
          subtitle: const Text('Available'),
          trailing: const Icon(Icons.chevron_right),
          onTap: () =>
              pagePush(context, (context) => LessonScreen(lang: .java)),
        ),
      ],
    );
  }
}

class LessonScreen extends StatelessWidget {
  LessonScreen({super.key, required this.lang})
    : concepts = switch (lang) {
        .rust => RustConcept.values.map((e) => e.toString()).toList(),
        .sql => SqlConcept.values.map((e) => e.toString()).toList(),
        .java => JavaConcept.values.map((e) => e.toString()).toList(),
      },

      icon = switch (lang) {
        .rust => DevIcons.rustOriginal,
        .sql => DevIcons.sqlitePlain,
        .java => DevIcons.javaPlain,
      };

  final DrillLanguage lang;
  final List<String> concepts;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Lessons - $lang')),
      body: ListView.separated(
        padding: const .symmetric(vertical: 5, horizontal: 10),
        itemCount: concepts.length,
        itemBuilder: (context, idx) => ListTile(
          leading: Icon(icon),
          title: Text(concepts[idx]),
          trailing: const Icon(Icons.chevron_right),
          onTap: () {
            final concept = concepts[idx];
            final page = switch (lang) {
              .rust => RustLesson(concept: concept),
              .java => JavaLesson(concept: concept),
              .sql => SQLLesson(concept: concept),
            };
            pagePush(context, (context) => page);
          },
        ),
        separatorBuilder: (context, _) => const SizedBox(height: 20),
      ),
    );
  }
}
