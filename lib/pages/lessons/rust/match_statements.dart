import 'package:material_ui/material_ui.dart';
import 'package:syncards/pages/lessons/lesson_content.dart';
import 'package:syncards/rust/api.dart';

class RustMatchStatementsLesson extends StatelessWidget {
  const RustMatchStatementsLesson({super.key});

  @override
  Widget build(BuildContext context) => const LessonContent(
    language: DrillLanguage.rust,
    title: '''Match Statements''',
    introduction: '''`match` compares a value against patterns. Each arm handles a case, and `_` is the catch-all pattern.''',
    examples: [
      (
        'Match values to patterns',
        '''let day = 2;
match day {
    1 => println!("Monday"),
    2 => println!("Tuesday"),
    _ => println!("Another day"),
}''',
      ),
    ],
  );
}
