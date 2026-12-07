import 'package:flutter_code_editor/flutter_code_editor.dart';
import 'package:material_ui/material_ui.dart';
import 'package:syncards/rust/api.dart';
import 'package:syncards/rust/api/diagnostics.dart';
import 'package:syncards/widgets/code_editor.dart';

class CodeViewScreen extends StatefulWidget {
  const CodeViewScreen({
    super.key,
    required this.title,
    required this.lang,
    required this.code,
    required this.d,
  });

  final String title;
  final String code;
  final DrillLanguage lang;
  final List<Diagnostic> d;

  @override
  State<CodeViewScreen> createState() => _CodeViewScreen();
}

class _CodeViewScreen extends State<CodeViewScreen> {
  late CodeEditor editor;

  @override
  void initState() {
    super.initState();
    editor = CodeEditor(
      lang: widget.lang,
      diagnostics: widget.d,
      initText: widget.code,
      editable: false,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Drill - ${widget.title}')),
      body: editor,
    );
  }
}

class SyncardsAnalyzer extends AbstractAnalyzer {
  const SyncardsAnalyzer({required this.d});
  final List<Diagnostic> d;

  @override
  Future<AnalysisResult> analyze(Code code) async {
    return AnalysisResult(
      issues: d
          .map(
            (d) => Issue(
              line: d.line?.toInt() ?? 0,
              message: d.message,
              type: switch (d.grade) {
                .again => .error,
                .hard => .warning,
                .good => .info,
                .easy => .info,
              },
            ),
          )
          .toList(),
    );
  }
}
