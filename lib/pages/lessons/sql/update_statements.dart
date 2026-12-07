import 'package:material_ui/material_ui.dart';
import 'package:syncards/pages/lessons/lesson_content.dart';
import 'package:syncards/rust/api.dart';

class SQLUpdateStatementsLesson extends StatelessWidget {
  const SQLUpdateStatementsLesson({super.key});

  @override
  Widget build(BuildContext context) => const LessonContent(
    language: DrillLanguage.sql,
    title: '''Update Statements''',
    introduction: '''`UPDATE` changes existing rows. Use `WHERE` to limit which rows are changed.''',
    examples: [
      (
        'Change selected records',
        '''UPDATE students
SET age = 22
WHERE id = 1;''',
      ),
    ],
  );
}
