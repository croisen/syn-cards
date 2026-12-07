import 'package:material_ui/material_ui.dart';
import 'package:syncards/pages/lessons/lesson_content.dart';
import 'package:syncards/rust/api.dart';

class JavaForLoopsLesson extends StatelessWidget {
  const JavaForLoopsLesson({super.key});

  @override
  Widget build(BuildContext context) => const LessonContent(
    language: DrillLanguage.java,
    title: '''For Loops''',
    introduction: '''A `for` loop has an initializer, a condition, and an update expression. The body runs while the condition remains true.''',
    examples: [
      (
        'Count through a range',
        '''for (int i = 0; i < 5; i++) {
    System.out.println(i);
}''',
      ),
    ],
  );
}
