import 'package:material_ui/material_ui.dart';
import 'package:syncards/pages/lessons/lesson_content.dart';
import 'package:syncards/rust/api.dart';

class SQLDeleteStatementsLesson extends StatelessWidget {
  const SQLDeleteStatementsLesson({super.key});

  @override
  Widget build(BuildContext context) => const LessonContent(
    language: DrillLanguage.sql,
    title: '''Delete Statements''',
    introduction: '''`DELETE` removes rows. Include a `WHERE` clause when you only intend to remove matching rows.''',
    examples: [
      (
        'Remove selected records',
        '''DELETE FROM students
WHERE id = 1;''',
      ),
    ],
  );
}
