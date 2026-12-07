import 'package:material_ui/material_ui.dart';
import 'package:syncards/pages/lessons/java/lessons.dart';

class JavaLesson extends StatelessWidget {
  const JavaLesson({super.key, required this.concept});
  final String concept;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Java Lesson - $concept')),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: lessonForConcept(concept),
        ),
      ),
    );
  }
}
