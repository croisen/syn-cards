import 'package:flutter/widgets.dart';

import 'select_statements.dart';
import 'where_clauses.dart';
import 'order_by_clauses.dart';
import 'group_by_clauses.dart';
import 'having_clauses.dart';
import 'join_statements.dart';
import 'aggregate_functions.dart';
import 'insert_statements.dart';
import 'update_statements.dart';
import 'delete_statements.dart';
import 'create_table.dart';
import 'alter_table.dart';
import 'drop_table.dart';
import 'truncate_table.dart';
import 'add_column.dart';
import 'drop_column.dart';
import 'rename_table.dart';

Widget lessonForConcept(String concept) => switch (concept) {
  'Select Statements' => const SQLSelectStatementsLesson(),
  'Where Clauses' => const SQLWhereClausesLesson(),
  'Order By Clauses' => const SQLOrderByClausesLesson(),
  'Group By Clauses' => const SQLGroupByClausesLesson(),
  'Having Clauses' => const SQLHavingClausesLesson(),
  'Join Statements' => const SQLJoinStatementsLesson(),
  'Aggregate Functions' => const SQLAggregateFunctionsLesson(),
  'Insert Statements' => const SQLInsertStatementsLesson(),
  'Update Statements' => const SQLUpdateStatementsLesson(),
  'Delete Statements' => const SQLDeleteStatementsLesson(),
  'Create Table' => const SQLCreateTableLesson(),
  'Alter Table' => const SQLAlterTableLesson(),
  'Drop Table' => const SQLDropTableLesson(),
  'Truncate Table' => const SQLTruncateTableLesson(),
  'Add Column' => const SQLAddColumnLesson(),
  'Drop Column' => const SQLDropColumnLesson(),
  'Rename Table' => const SQLRenameTableLesson(),
  _ => const SizedBox.shrink(),
};
