import 'package:material_ui/material_ui.dart';
import 'package:syncards/pages/lessons/lesson_content.dart';
import 'package:syncards/rust/api.dart';

class RustLoopStatementsLesson extends StatelessWidget {
  const RustLoopStatementsLesson({super.key});

  @override
  Widget build(BuildContext context) => const LessonContent(
    language: DrillLanguage.rust,
    title: '''Loop Statements''',
    introduction: '''`loop` repeats indefinitely until control leaves it. Use `break` to stop, or `break value` to return a value from the loop.''',
    examples: [
      (
        'Exit a loop with a value',
        '''let mut count = 0;
let result = loop {
    count += 1;
    if count == 3 {
        break count;
    }
};
println!("{}", result);''',
      ),
    ],
  );
}
