import 'package:material_ui/material_ui.dart';
import 'package:syncards/pages/lessons/lesson_content.dart';
import 'package:syncards/rust/api.dart';

class JavaVariableDeclarationLesson extends StatelessWidget {
  const JavaVariableDeclarationLesson({super.key});

  @override
  Widget build(BuildContext context) => const LessonContent(
    language: DrillLanguage.java,
    title: '''Variable Declaration''',
    introduction: '''A variable declaration gives a value a name and type. Use `int`, `double`, or `String` for common values.''',
    examples: [
      (
        'Declare values of different types',
        '''int age = 21;
double price = 19.99;
String name = "Ada";
System.out.println(name);''',
      ),
    ],
  );
}
