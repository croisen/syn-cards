import 'package:material_ui/material_ui.dart';
import 'package:syncards/pages/lessons/lesson_content.dart';
import 'package:syncards/rust/api.dart';

class SQLInsertStatementsLesson extends StatelessWidget {
  const SQLInsertStatementsLesson({super.key});

  @override
  Widget build(BuildContext context) => const LessonContent(
    language: DrillLanguage.sql,
    title: '''Insert Statements''',
    introduction: '''`INSERT INTO` adds a row. List the target columns and provide values in the same order.''',
    examples: [
      (
        'Add a record',
        '''INSERT INTO students (name, age)
VALUES ('Ada', 21);''',
      ),
    ],
  );
}
