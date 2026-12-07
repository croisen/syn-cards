import 'package:material_ui/material_ui.dart';
import 'package:syncards/pages/lessons/lesson_content.dart';
import 'package:syncards/rust/api.dart';

class JavaFunctionDeclarationLesson extends StatelessWidget {
  const JavaFunctionDeclarationLesson({super.key});

  @override
  Widget build(BuildContext context) => const LessonContent(
    language: DrillLanguage.java,
    title: '''Function Declaration''',
    introduction: '''In Java, methods are declared inside a class. Specify a return type, method name, and typed parameters.''',
    examples: [
      (
        'Declare and call a method',
        '''public static int add(int a, int b) {
    return a + b;
}

// Call from main:
int total = add(3, 5);
System.out.println(total);''',
      ),
    ],
  );
}
