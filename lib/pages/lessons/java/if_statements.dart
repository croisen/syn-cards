import 'package:material_ui/material_ui.dart';
import 'package:syncards/pages/lessons/lesson_content.dart';
import 'package:syncards/rust/api.dart';

class JavaIfStatementsLesson extends StatelessWidget {
  const JavaIfStatementsLesson({super.key});

  @override
  Widget build(BuildContext context) => const LessonContent(
    language: DrillLanguage.java,
    title: '''If Statements''',
    introduction: '''An `if` statement runs its body when its condition is true. An `else` block handles the other case.''',
    examples: [
      (
        'Choose between two branches',
        '''int temperature = 18;
if (temperature >= 20) {
    System.out.println("Warm");
} else {
    System.out.println("Cool");
}''',
      ),
    ],
  );
}
