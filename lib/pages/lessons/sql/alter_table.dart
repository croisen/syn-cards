import 'package:material_ui/material_ui.dart';
import 'package:syncards/pages/lessons/lesson_content.dart';
import 'package:syncards/rust/api.dart';

class SQLAlterTableLesson extends StatelessWidget {
  const SQLAlterTableLesson({super.key});

  @override
  Widget build(BuildContext context) => const LessonContent(
    language: DrillLanguage.sql,
    title: '''Alter Table''',
    introduction: '''`ALTER TABLE` changes an existing table structure. The action depends on the SQL dialect.''',
    examples: [
      (
        'Change a table definition',
        '''ALTER TABLE students
ADD COLUMN email VARCHAR(255);''',
      ),
    ],
  );
}
