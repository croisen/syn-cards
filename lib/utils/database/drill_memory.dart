import 'package:flutter/foundation.dart';
import 'package:syncards/rust/api.dart';

// hack for differing int sizes
int _sqliteInt(Object? value) => value is BigInt ? value.toInt() : value as int;
dynamic _platformInt(int value) => kIsWeb ? BigInt.from(value) : value;

Map<String, Object?> drillMemoryToMap(DrillMemory m) {
  return {
    if (m.colId != BigInt.zero) 'col_id': m.colId.toInt(),
    'concept': m.concept,
    'stability': m.memory?.stability,
    'difficulty': m.memory?.difficulty,
    'stability_fast': m.memory?.stabilityFast,
    'last_review': m.lastReview != null ? _sqliteInt(m.lastReview) : null,
    'due': _sqliteInt(m.dueDate),
  };
}

DrillMemory drillMemoryFromMap(Map<String, Object?> map) {
  final stability = map['stability'];
  final difficulty = map['difficulty'];
  final stabilityFast = map['stability_fast'];

  return DrillMemory(
    id: BigInt.from(map['col_id'] as num),
    concept: map['concept'] as String,
    memory: stability == null || difficulty == null || stabilityFast == null
        ? null
        : MemoryState(
            stability: stability as double,
            difficulty: difficulty as double,
            stabilityFast: stabilityFast as double,
          ),
    lastReview: map['last_review'] != null
        ? _platformInt(map['last_review'] as int)
        : null,
    dueDate: _platformInt(map['due'] as int),
  );
}
