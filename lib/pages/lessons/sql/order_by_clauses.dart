import 'package:material_ui/material_ui.dart';
import 'package:syncards/pages/lessons/lesson_content.dart';
import 'package:syncards/rust/api.dart';

class SQLOrderByClausesLesson extends StatelessWidget {
  const SQLOrderByClausesLesson({super.key});

  @override
  Widget build(BuildContext context) => const LessonContent(
    language: DrillLanguage.sql,
    title: '''Order By Clauses''',
    introduction: '''`ORDER BY` sorts returned rows. The default is ascending (`ASC`); use `DESC` for descending order.''',
    examples: [
      (
        'Sort query results',
        '''SELECT name, age
FROM students
ORDER BY age DESC;''',
      ),
    ],
  );
}
