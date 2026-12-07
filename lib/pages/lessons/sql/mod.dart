import 'package:material_ui/material_ui.dart';
import 'package:syncards/pages/lessons/sql/lessons.dart';

class SQLLesson extends StatelessWidget {
  const SQLLesson({super.key, required this.concept});
  final String concept;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('SQL Lesson - $concept')),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: lessonForConcept(concept),
        ),
      ),
    );
  }
}
