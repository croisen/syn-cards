import 'package:material_ui/material_ui.dart';
import 'package:syncards/pages/lessons/lesson_content.dart';
import 'package:syncards/rust/api.dart';

class SQLRenameTableLesson extends StatelessWidget {
  const SQLRenameTableLesson({super.key});

  @override
  Widget build(BuildContext context) => const LessonContent(
    language: DrillLanguage.sql,
    title: '''Rename Table''',
    introduction: '''Rename a table with `ALTER TABLE ... RENAME TO` in SQL dialects that support this syntax.''',
    examples: [
      (
        'Rename a table',
        '''ALTER TABLE old_students
RENAME TO students;''',
      ),
    ],
  );
}
