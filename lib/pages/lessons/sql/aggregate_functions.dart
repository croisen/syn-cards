import 'package:material_ui/material_ui.dart';
import 'package:syncards/pages/lessons/lesson_content.dart';
import 'package:syncards/rust/api.dart';

class SQLAggregateFunctionsLesson extends StatelessWidget {
  const SQLAggregateFunctionsLesson({super.key});

  @override
  Widget build(BuildContext context) => const LessonContent(
    language: DrillLanguage.sql,
    title: '''Aggregate Functions''',
    introduction: '''Aggregate functions summarize multiple rows. Common examples include `COUNT`, `SUM`, `AVG`, `MIN`, and `MAX`.''',
    examples: [
      (
        'Calculate a summary value',
        '''SELECT AVG(grade) AS average_grade
FROM students;''',
      ),
    ],
  );
}
