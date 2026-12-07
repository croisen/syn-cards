import 'package:material_ui/material_ui.dart';
import 'package:syncards/pages/lessons/lesson_content.dart';
import 'package:syncards/rust/api.dart';

class SQLGroupByClausesLesson extends StatelessWidget {
  const SQLGroupByClausesLesson({super.key});

  @override
  Widget build(BuildContext context) => const LessonContent(
    language: DrillLanguage.sql,
    title: '''Group By Clauses''',
    introduction: '''`GROUP BY` collects rows with the same value so aggregate functions can summarize each group.''',
    examples: [
      (
        'Count records in each group',
        '''SELECT course_id, COUNT(*) AS total
FROM enrollments
GROUP BY course_id;''',
      ),
    ],
  );
}
