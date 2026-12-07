import 'package:material_ui/material_ui.dart';
import 'package:syncards/pages/lessons/lesson_content.dart';
import 'package:syncards/rust/api.dart';

class JavaSwitchCaseStatementsLesson extends StatelessWidget {
  const JavaSwitchCaseStatementsLesson({super.key});

  @override
  Widget build(BuildContext context) => const LessonContent(
    language: DrillLanguage.java,
    title: '''Switch Case Statements''',
    introduction: '''A `switch` selects a branch using a value. Use `break` to prevent execution from continuing into the next case, and `default` for unmatched values.''',
    examples: [
      (
        'Select a matching case',
        '''int day = 2;
switch (day) {
    case 1:
        System.out.println("Monday");
        break;
    case 2:
        System.out.println("Tuesday");
        break;
    default:
        System.out.println("Another day");
}''',
      ),
    ],
  );
}
