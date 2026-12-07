import 'package:material_ui/material_ui.dart';
import 'package:syncards/pages/lessons/lesson_content.dart';
import 'package:syncards/rust/api.dart';

class RustVariableDeclarationLesson extends StatelessWidget {
  const RustVariableDeclarationLesson({super.key});

  @override
  Widget build(BuildContext context) => const LessonContent(
    language: DrillLanguage.rust,
    title: '''Variable Declaration''',
    introduction: '''Variables store values. Use `let` to create an immutable binding; add `mut` when the value needs to change. Rust can infer the type, or you can write it explicitly.''',
    examples: [
      (
        'A variable and a mutable update',
        '''let name = "Ada";
let mut score: i32 = 10;
score = score + 5;
println!("{}: {}", name, score);''',
      ),
    ],
  );
}
