import 'package:material_ui/material_ui.dart';
import 'package:syncards/pages/lessons/lesson_content.dart';
import 'package:syncards/rust/api.dart';

class RustForLoopsLesson extends StatelessWidget {
  const RustForLoopsLesson({super.key});

  @override
  Widget build(BuildContext context) => const LessonContent(
    language: DrillLanguage.rust,
    title: '''For Loops''',
    introduction: '''A `for` loop visits each item in an iterator. A range like `0..5` includes 0 and excludes 5.''',
    examples: [
      (
        'Iterate over a range',
        '''for number in 0..5 {
    println!("{}", number);
}''',
      ),
    ],
  );
}
