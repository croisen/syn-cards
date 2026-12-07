import 'package:material_ui/material_ui.dart';
import 'package:syncards/pages/lessons/lesson_content.dart';
import 'package:syncards/rust/api.dart';

class SQLAddColumnLesson extends StatelessWidget {
  const SQLAddColumnLesson({super.key});

  @override
  Widget build(BuildContext context) => const LessonContent(
    language: DrillLanguage.sql,
    title: '''Add Column''',
    introduction: '''Add a column with `ALTER TABLE ... ADD COLUMN`, specifying its name and type.''',
    examples: [
      (
        'Add a field to a table',
        '''ALTER TABLE students
ADD COLUMN email VARCHAR(255);''',
      ),
    ],
  );
}
