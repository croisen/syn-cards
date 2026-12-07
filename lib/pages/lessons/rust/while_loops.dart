import 'package:material_ui/material_ui.dart';
import 'package:syncards/pages/lessons/lesson_content.dart';
import 'package:syncards/rust/api.dart';

class RustWhileLoopsLesson extends StatelessWidget {
  const RustWhileLoopsLesson({super.key});

  @override
  Widget build(BuildContext context) => const LessonContent(
    language: DrillLanguage.rust,
    title: '''While Loops''',
    introduction: '''A `while` loop repeats as long as its condition is true. Update the condition variable inside the loop to eventually stop.''',
    examples: [
      (
        'Repeat while a condition is true',
        '''let mut count = 0;
while count < 3 {
    println!("{}", count);
    count += 1;
}''',
      ),
    ],
  );
}
