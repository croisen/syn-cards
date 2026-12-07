import 'package:material_ui/material_ui.dart';
import 'package:syncards/pages/lessons/lesson_content.dart';
import 'package:syncards/rust/api.dart';

class SQLHavingClausesLesson extends StatelessWidget {
  const SQLHavingClausesLesson({super.key});

  @override
  Widget build(BuildContext context) => const LessonContent(
    language: DrillLanguage.sql,
    title: '''Having Clauses''',
    introduction: '''`HAVING` filters groups after aggregation. Use `WHERE` to filter individual rows before grouping.''',
    examples: [
      (
        'Filter aggregated groups',
        '''SELECT course_id, COUNT(*) AS total
FROM enrollments
GROUP BY course_id
HAVING COUNT(*) >= 2;''',
      ),
    ],
  );
}
