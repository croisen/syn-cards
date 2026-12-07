import 'package:flutter/widgets.dart';

import 'variable_declaration.dart';
import 'function_declaration.dart';
import 'if_statements.dart';
import 'for_loops.dart';
import 'while_loops.dart';
import 'loop_statements.dart';
import 'match_statements.dart';

Widget lessonForConcept(String concept) => switch (concept) {
  'Variable Declaration' => const RustVariableDeclarationLesson(),
  'Function Declaration' => const RustFunctionDeclarationLesson(),
  'If Statements' => const RustIfStatementsLesson(),
  'For Loops' => const RustForLoopsLesson(),
  'While Loops' => const RustWhileLoopsLesson(),
  'Loop Statements' => const RustLoopStatementsLesson(),
  'Match Statements' => const RustMatchStatementsLesson(),
  _ => const SizedBox.shrink(),
};
