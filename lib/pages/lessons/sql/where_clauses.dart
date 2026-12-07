import 'package:material_ui/material_ui.dart';
import 'package:syncards/pages/lessons/lesson_content.dart';
import 'package:syncards/rust/api.dart';

class SQLWhereClausesLesson extends StatelessWidget {
  const SQLWhereClausesLesson({super.key});

  @override
  Widget build(BuildContext context) => const LessonContent(
    language: DrillLanguage.sql,
    title: '''Where Clauses''',
    introduction: '''`WHERE` filters rows before they are returned. Combine comparisons with `AND` or `OR`.''',
    examples: [
      (
        'Filter rows by a condition',
        '''SELECT name, age
FROM students
WHERE age >= 18;''',
      ),
    ],
  );
}
