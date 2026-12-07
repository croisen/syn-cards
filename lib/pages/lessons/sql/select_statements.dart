import 'package:material_ui/material_ui.dart';
import 'package:syncards/pages/lessons/lesson_content.dart';
import 'package:syncards/rust/api.dart';

class SQLSelectStatementsLesson extends StatelessWidget {
  const SQLSelectStatementsLesson({super.key});

  @override
  Widget build(BuildContext context) => const LessonContent(
    language: DrillLanguage.sql,
    title: '''Select Statements''',
    introduction: '''`SELECT` chooses which columns to return, and `FROM` identifies the source table. Use `*` to select every column.''',
    examples: [
      (
        'Choose specific columns',
        '''SELECT name, age
FROM students;''',
      ),
    ],
  );
}
