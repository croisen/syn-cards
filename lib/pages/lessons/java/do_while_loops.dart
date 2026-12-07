import 'package:material_ui/material_ui.dart';
import 'package:syncards/pages/lessons/lesson_content.dart';
import 'package:syncards/rust/api.dart';

class JavaDoWhileLoopsLesson extends StatelessWidget {
  const JavaDoWhileLoopsLesson({super.key});

  @override
  Widget build(BuildContext context) => const LessonContent(
    language: DrillLanguage.java,
    title: '''Do While Loops''',
    introduction: '''A `do-while` loop checks its condition after the body, so it always runs at least once.''',
    examples: [
      (
        'Run the body before checking',
        '''int count = 0;
do {
    System.out.println(count);
    count++;
} while (count < 3);''',
      ),
    ],
  );
}
