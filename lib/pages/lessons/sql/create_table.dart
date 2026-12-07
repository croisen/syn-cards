import 'package:material_ui/material_ui.dart';
import 'package:syncards/pages/lessons/lesson_content.dart';
import 'package:syncards/rust/api.dart';

class SQLCreateTableLesson extends StatelessWidget {
  const SQLCreateTableLesson({super.key});

  @override
  Widget build(BuildContext context) => const LessonContent(
    language: DrillLanguage.sql,
    title: '''Create Table''',
    introduction: '''`CREATE TABLE` defines a table and its columns. Constraints such as `PRIMARY KEY` enforce rules on the data.''',
    examples: [
      (
        'Define a table',
        '''CREATE TABLE students (
    id INT PRIMARY KEY,
    name VARCHAR(100),
    age INT
);''',
      ),
    ],
  );
}
