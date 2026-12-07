import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:syncards/pages/drills/drill_eval.dart';
import 'package:syncards/rust/api.dart';
import 'package:syncards/rust/api/java.dart';
import 'package:syncards/rust/api/rust.dart';
import 'package:syncards/rust/api/sql.dart';
import 'package:syncards/utils/colors/mod.dart';
import 'package:syncards/utils/database/mod.dart';
import 'package:syncards/utils/route.dart';
import 'package:syncards/utils/settings.dart';
import 'package:syncards/widgets/code_editor.dart';

class DrillScreen extends StatefulWidget {
  const DrillScreen({
    super.key,
    required this.lang,
    required this.col,
    required this.comp,
  });
  final DrillLanguage lang;
  final DrillCollection col;
  final Completer<void> comp;

  @override
  State<StatefulWidget> createState() => _DrillScreen();
}

class _DrillScreen extends State<DrillScreen> {
  late CodeEditor editor;
  late List<(bool, String)> conditions;
  late String concept;
  late String answer;
  late String expectedOutput;
  late Object drill;
  final key = GlobalKey<CodeEditorState>();
  bool wasReplaced = false;
  bool finished = false;
  bool showConditions = true;

  @override
  void initState() {
    super.initState();

    final due = widget.col.dueConcept();
    if (due != null) {
      concept = due;
      switch (widget.lang) {
        case .rust:
          final d = RustConcept.fromString(s: due).makeDrill();
          drill = d;
          conditions = d.conditions;
          answer = d.answer;
          expectedOutput = d.expectedOutput;
          break;
        case .java:
          final d = JavaConcept.fromString(s: due).makeDrill();
          drill = d;
          conditions = d.conditions;
          answer = d.answer;
          expectedOutput = d.expectedOutput;
          break;
        case .sql:
          final d = SqlConcept.fromString(s: due).makeDrill();
          drill = d;
          conditions = d.conditions;
          answer = d.answer;
          expectedOutput = d.expectedOutput;
          break;
      }
    } else {
      finished = true;
      concept = 'Finished';
      expectedOutput = '';
    }

    expectedOutput = expectedOutput.isNotEmpty ? expectedOutput : 'None';

    final init = switch (widget.lang) {
      .rust => 'fn main() {\n    // Answer goes here\n}',
      .java => 'class Main {\n  public static void main(String[] args) {\n    // Answer goes here\n  }\n}',
      .sql => '-- Answer goes here',
    };

    editor = CodeEditor(
      key: key,
      lang: widget.lang,
      diagnostics: [],
      initText: init,
      editable: true,
      expands: true,
    );
  }

  void _dismissConditions() {
    setState(() => showConditions = false);
  }

  void _toggleConditions() {
    setState(() => showConditions = !showConditions);
  }

  Widget editor_(BuildContext context) {
    final p = Provider.of<Settings>(context, listen: true);
    final b = MediaQuery.platformBrightnessOf(context);
    final o = MediaQuery.orientationOf(context);
    final t = SyncardsAppTheme(s: p, platformMode: b);
    final theme = Theme.of(context);

    return switch (o) {
      .landscape => Row(
        children: [
          Expanded(
            flex: 2,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 8, 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Row(
                    children: [
                      Icon(Icons.info_outline, size: 32),
                      SizedBox(width: 8),
                      Text('Conditions'),
                    ],
                  ),
                  const SizedBox(height: 6),
                  ...conditions.map(
                    (c) => Text(
                      c.$2,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        fontFamily: 'monospace',
                      ),
                    ),
                  ),
                  const Spacer(),
                  Row(
                    mainAxisAlignment: .spaceEvenly,
                    children: [
                      OutlinedButton(
                        onPressed: () async {
                          wasReplaced = true;
                          widget.col.reviewDrill(
                            concept: concept,
                            grade: .again,
                          );
                          await DatabaseHelper.instance.saveCollection(
                            widget.col,
                          );

                          if (context.mounted) {
                            pageReplace(
                              context,
                              (context) => DrillScreen(
                                col: widget.col,
                                lang: widget.col.lang,
                                comp: widget.comp,
                              ),
                            );
                          }
                        },
                        style: OutlinedButton.styleFrom(
                          backgroundColor: t.color_(.red),
                          foregroundColor: t.scheme_(t.mode_()).onSurface,
                        ),
                        child: const Text('Skip'),
                      ),
                      const SizedBox(width: 12),
                      ElevatedButton(
                        onPressed: () {
                          wasReplaced = true;
                          pageReplace(
                            context,
                            (context) => DrillEval(
                              col: widget.col,
                              comp: widget.comp,
                              drill: drill,
                              userAnswer: key.currentState?.text ?? '',
                            ),
                          );
                        },
                        child: const Text('Submit'),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          const VerticalDivider(width: 1),
          Expanded(
            flex: 3,
            child: Column(
              children: [
                Expanded(flex: 3, child: editor),
                const Divider(),
                Expanded(
                  flex: 1,
                  child: Container(
                    width: double.infinity,
                    padding: const .all(10),
                    child: Column(
                      crossAxisAlignment: .start,
                      children: [
                        Text(
                          'Expected Output',
                          style: theme.textTheme.titleLarge,
                        ),
                        const SizedBox(height: 12),
                        Expanded(
                          child: SingleChildScrollView(
                            child: SizedBox(
                              width: double.infinity,
                              child: SelectableText(
                                expectedOutput,
                                style: theme.textTheme.bodyLarge?.copyWith(
                                  fontFamily: 'monospace',
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
      .portrait => Stack(
        fit: .expand,
        clipBehavior: .none,
        children: [
          editor,
          if (showConditions)
            Positioned(
              top: 0,
              left: 0,
              right: 0,
              child: Material(
                elevation: 8,
                color: Theme.of(context).cardColor,
                child: SafeArea(
                  bottom: false,
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(16, 12, 8, 16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Row(
                          children: [
                            const Icon(Icons.info_outline, size: 20),
                            const SizedBox(width: 8),
                            const Text('Conditions'),
                            const Spacer(),
                            IconButton(
                              icon: const Icon(Icons.close),
                              onPressed: _dismissConditions,
                              visualDensity: VisualDensity.standard,
                            ),
                          ],
                        ),
                        const SizedBox(height: 6),
                        ...conditions.map(
                          (c) => Text(
                            c.$2,
                            style: theme.textTheme.bodyMedium?.copyWith(
                              fontFamily: 'monospace',
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),

          if (showConditions)
            Positioned(
              bottom: MediaQuery.paddingOf(context).bottom + 20,
              left: 1,
              right: 1,
              child: Row(
                mainAxisAlignment: .spaceEvenly,
                children: [
                  OutlinedButton(
                    onPressed: () async {
                      wasReplaced = true;
                      widget.col.reviewDrill(concept: concept, grade: .again);
                      await DatabaseHelper.instance.saveCollection(widget.col);

                      if (context.mounted) {
                        pageReplace(
                          context,
                          (context) => DrillScreen(
                            col: widget.col,
                            lang: widget.col.lang,
                            comp: widget.comp,
                          ),
                        );
                      }
                    },
                    style: OutlinedButton.styleFrom(
                      backgroundColor: t.color_(.red),
                      foregroundColor: t.scheme_(t.mode_()).onSurface,
                    ),
                    child: const Text('Skip'),
                  ),
                  const SizedBox(width: 12),
                  ElevatedButton(
                    onPressed: () {
                      wasReplaced = true;
                      pageReplace(
                        context,
                        (context) => DrillEval(
                          col: widget.col,
                          comp: widget.comp,
                          drill: drill,
                          userAnswer: key.currentState?.text ?? '',
                        ),
                      );
                    },
                    child: const Text('Submit'),
                  ),
                ],
              ),
            ),
        ],
      ),
    };
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    widget.col.sortByRetrieve();
    final mostDue = widget.col.collection.firstOrNull;
    return PopScope(
      onPopInvokedWithResult: (didPop, _) {
        if (didPop && !wasReplaced) {
          widget.comp.complete();
        }
      },
      child: Scaffold(
        appBar: AppBar(title: Text('Drill - $concept')),
        floatingActionButton: FloatingActionButton(
          onPressed: _toggleConditions,
          child: const Icon(Icons.priority_high),
        ),
        body: finished
            ? Center(
                child: Column(
                  crossAxisAlignment: .center,
                  mainAxisAlignment: .center,
                  children: [
                    Text(
                      'All due drills has been finished',
                      style: theme.textTheme.headlineLarge,
                    ),

                    if (mostDue != null)
                      Text(
                        'Next Drill Is ${mostDue.dueDateStr()}',
                        style: theme.textTheme.titleLarge,
                      ),
                  ],
                ),
              )
            : editor_(context),
      ),
    );
  }
}
