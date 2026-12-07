import 'package:material_ui/material_ui.dart';
import 'package:syncards/pages/lessons/lesson_content.dart';
import 'package:syncards/rust/api.dart';

class JavaWhileLoopsLesson extends StatelessWidget {
  const JavaWhileLoopsLesson({super.key});

  @override
  Widget build(BuildContext context) => const LessonContent(
    language: DrillLanguage.java,
    title: '''While Loops''',
    introduction: '''A `while` loop checks its condition before each iteration. Make sure the body eventually changes the condition.''',
    examples: [
      (
        'Repeat while a condition is true',
        '''int count = 0;
while (count < 3) {
    System.out.println(count);
    count++;
}''',
      ),
    ],
  );
}
