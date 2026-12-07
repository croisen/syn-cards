import 'package:material_ui/material_ui.dart';
import 'package:syncards/pages/lessons/lesson_content.dart';
import 'package:syncards/rust/api.dart';

class RustFunctionDeclarationLesson extends StatelessWidget {
  const RustFunctionDeclarationLesson({super.key});

  @override
  Widget build(BuildContext context) => const LessonContent(
    language: DrillLanguage.rust,
    title: '''Function Declaration''',
    introduction: '''Functions package reusable behavior. Declare parameters with their types and state the return type after `->`. The final expression is returned when it has no semicolon.''',
    examples: [
      (
        'A function with parameters and a return value',
        '''fn add(a: i32, b: i32) -> i32 {
    a + b
}

fn main() {
    println!("{}", add(3, 5));
}''',
      ),
    ],
  );
}
