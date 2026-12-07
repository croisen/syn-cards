import 'package:material_ui/material_ui.dart';
import 'package:syncards/pages/lessons/lesson_content.dart';
import 'package:syncards/rust/api.dart';

class SQLDropTableLesson extends StatelessWidget {
  const SQLDropTableLesson({super.key});

  @override
  Widget build(BuildContext context) => const LessonContent(
    language: DrillLanguage.sql,
    title: '''Drop Table''',
    introduction: '''`DROP TABLE` removes a table and its data. This is different from deleting individual rows.''',
    examples: [('''Remove a table''', '''DROP TABLE temporary_students;''')],
  );
}
