import 'package:material_ui/material_ui.dart';
import 'package:syncards/pages/lessons/lesson_content.dart';
import 'package:syncards/rust/api.dart';

class RustIfStatementsLesson extends StatelessWidget {
  const RustIfStatementsLesson({super.key});

  @override
  Widget build(BuildContext context) => const LessonContent(
    language: DrillLanguage.rust,
    title: '''If Statements''',
    introduction: '''An `if` expression chooses a branch based on a boolean condition. Use `else` for the alternative path. Conditions do not need parentheses.''',
    examples: [
      (
        'Choose between two branches',
        '''let temperature = 18;
if temperature >= 20 {
    println!("Warm");
} else {
    println!("Cool");
}''',
      ),
    ],
  );
}
