import 'package:flutter/widgets.dart';

import 'variable_declaration.dart';
import 'function_declaration.dart';
import 'if_statements.dart';
import 'for_loops.dart';
import 'while_loops.dart';
import 'do_while_loops.dart';
import 'switch_case_statements.dart';

Widget lessonForConcept(String concept) => switch (concept) {
  'Variable Declaration' => const JavaVariableDeclarationLesson(),
  'Function Declaration' => const JavaFunctionDeclarationLesson(),
  'If Statements' => const JavaIfStatementsLesson(),
  'For Loops' => const JavaForLoopsLesson(),
  'While Loops' => const JavaWhileLoopsLesson(),
  'Do While Loops' => const JavaDoWhileLoopsLesson(),
  'Switch Case Statements' => const JavaSwitchCaseStatementsLesson(),
  _ => const SizedBox.shrink(),
};
