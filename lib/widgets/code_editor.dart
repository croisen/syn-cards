import 'package:flutter_code_editor/flutter_code_editor.dart';
import 'package:flutter_highlight/themes/atom-one-dark.dart';
import 'package:flutter_highlight/themes/atom-one-light.dart';
import 'package:flutter_highlight/themes/dracula.dart';
import 'package:flutter_highlight/themes/gruvbox-dark.dart';
import 'package:flutter_highlight/themes/gruvbox-light.dart';
import 'package:flutter_highlight/themes/nord.dart';
import 'package:flutter_highlight/themes/solarized-dark.dart';
import 'package:flutter_highlight/themes/solarized-light.dart';
import 'package:flutter_highlight/themes/tomorrow-night.dart';
import 'package:flutter_highlight/themes/tomorrow.dart';
import 'package:highlight/languages/java.dart';
import 'package:highlight/languages/rust.dart';
import 'package:highlight/languages/sql.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:syncards/rust/api.dart';
import 'package:syncards/rust/api/diagnostics.dart';
import 'package:syncards/utils/colors/mod.dart';
import 'package:syncards/utils/settings.dart';

import 'package:flutter/material.dart' as sdk;
import 'package:flutter_localizations/flutter_localizations.dart' as sdk_l10n;

class CodeEditor extends StatefulWidget {
  const CodeEditor({
    super.key,
    required this.lang,
    required this.diagnostics,
    required this.initText,
    required this.editable,
    this.expands = false,
  });
  final DrillLanguage lang;
  final String initText;
  final List<Diagnostic> diagnostics;
  final bool editable;
  final bool expands;

  @override
  State<CodeEditor> createState() => CodeEditorState();
}

class CodeEditorState extends State<CodeEditor> {
  late CodeController c;
  String get text => c.text;

  @override
  void initState() {
    super.initState();

    c = CodeController(
      text: widget.initText,
      readOnly: !widget.editable,
      analyzer: SyncardsAnalyzer(d: widget.diagnostics),
      language: switch (widget.lang) {
        .rust => rust,
        .java => java,
        .sql => sql,
      },
    );
  }

  Map<String, TextStyle> _theme(BuildContext context) {
    final s = Provider.of<Settings>(context);
    final p = MediaQuery.platformBrightnessOf(context);
    final t = SyncardsAppTheme(s: s, platformMode: p);
    final b = t.mode_();

    return switch (t.theme) {
      // aww no catpuccin
      .catpuccin => b == .dark ? atomOneDarkTheme : atomOneLightTheme,

      .dracula => draculaTheme,
      .gruvbox => b == .dark ? gruvboxDarkTheme : gruvboxLightTheme,
      .nord => nordTheme,
      .onedark => atomOneDarkTheme,
      .solarized => b == .dark ? solarizedDarkTheme : solarizedLightTheme,

      // or tokyonight
      .tokyonight => b == .dark ? tomorrowNightTheme : tomorrowTheme,
    };
  }

  @override
  Widget build(BuildContext context) {
    return sdk.Material(
      type: sdk.MaterialType.transparency,
      child: sdk.Localizations.override(
        context: context,
        delegates: const [
          sdk_l10n.GlobalMaterialLocalizations.delegate,
          sdk_l10n.GlobalWidgetsLocalizations.delegate,
        ],
        child: CodeTheme(
          data: CodeThemeData(styles: _theme(context)),
          child: CodeField(controller: c, expands: widget.expands),
        ),
      ),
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
