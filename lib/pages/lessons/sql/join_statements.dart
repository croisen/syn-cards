import 'package:material_ui/material_ui.dart';
import 'package:syncards/pages/lessons/lesson_content.dart';
import 'package:syncards/rust/api.dart';

class SQLJoinStatementsLesson extends StatelessWidget {
  const SQLJoinStatementsLesson({super.key});

  @override
  Widget build(BuildContext context) => const LessonContent(
    language: DrillLanguage.sql,
    title: '''Join Statements''',
    introduction: '''A join combines related rows from multiple tables. An `ON` condition describes how the rows match.''',
    examples: [
      (
        'Combine related tables',
        '''SELECT students.name, enrollments.course_id
FROM students
INNER JOIN enrollments
    ON students.id = enrollments.student_id;''',
      ),
    ],
  );
}
