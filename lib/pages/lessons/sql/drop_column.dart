import 'package:material_ui/material_ui.dart';
import 'package:syncards/pages/lessons/lesson_content.dart';
import 'package:syncards/rust/api.dart';

class SQLDropColumnLesson extends StatelessWidget {
  const SQLDropColumnLesson({super.key});

  @override
  Widget build(BuildContext context) => const LessonContent(
    language: DrillLanguage.sql,
    title: '''Drop Column''',
    introduction: '''Remove a column with `ALTER TABLE ... DROP COLUMN`. This permanently removes the column and its stored values.''',
    examples: [
      (
        'Remove a field from a table',
        '''ALTER TABLE students
DROP COLUMN email;''',
      ),
    ],
  );
}
