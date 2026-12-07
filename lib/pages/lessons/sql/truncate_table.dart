import 'package:material_ui/material_ui.dart';
import 'package:syncards/pages/lessons/lesson_content.dart';
import 'package:syncards/rust/api.dart';

class SQLTruncateTableLesson extends StatelessWidget {
  const SQLTruncateTableLesson({super.key});

  @override
  Widget build(BuildContext context) => const LessonContent(
    language: DrillLanguage.sql,
    title: '''Truncate Table''',
    introduction: '''`TRUNCATE TABLE` removes all rows while keeping the table structure. Support and behavior can vary by database.''',
    examples: [
      (
        '''Clear a table while retaining its structure''',
        '''TRUNCATE TABLE logs;''',
      ),
    ],
  );
}
