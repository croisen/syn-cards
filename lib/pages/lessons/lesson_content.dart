import 'package:material_ui/material_ui.dart';
import 'package:syncards/rust/api.dart';
import 'package:syncards/widgets/code_editor.dart';

class LessonContent extends StatelessWidget {
  const LessonContent({
    super.key,
    required this.language,
    required this.title,
    required this.introduction,
    required this.examples,
  });

  final DrillLanguage language;
  final String title;
  final String introduction;
  final List<(String, String)> examples;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(title, style: theme.textTheme.headlineMedium),
        const SizedBox(height: 12),
        Text(introduction, style: theme.textTheme.bodyLarge),
        const SizedBox(height: 20),
        for (final (heading, code) in examples) ...[
          Text(heading, style: theme.textTheme.titleLarge),
          const SizedBox(height: 8),
          SizedBox(
            width: double.infinity,
            height: 220,
            child: CodeEditor(
              lang: language,
              diagnostics: const [],
              initText: code,
              editable: false,
              expands: false,
            ),
          ),
          const SizedBox(height: 20),
        ],
      ],
    );
  }
}
