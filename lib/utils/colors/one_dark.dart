import 'package:material_ui/material_ui.dart';
import 'package:syncards/utils/colors/mod.dart';

// https://sethue.com/color-palette/one-dark

final redDark = const Color(0xffe06c75);
final yellowDark = const Color(0xff93691d);
final greenDark = const Color(0xff98c379);
final blueDark = const Color(0xff61afef);
final violetDark = const Color(0xff8a3fa0);

final baseDark = const Color(0xff181a1f);
final surfaceDark = const Color(0xff282c34);
final onSurfaceDark = const Color(0xfffbf1c7);

Color color(Brightness mode, SyncardsColor color) {
  return switch (color) {
    .red => redDark,
    .yellow => yellowDark,
    .green => greenDark,
    .blue => blueDark,
    .violet => violetDark,
  };
}

ColorScheme scheme(Brightness mode, SyncardsColor color2) {
  final c = color(mode, color2);
  return ColorScheme.fromSeed(
    brightness: mode,
    seedColor: c,
    primary: c,
    onPrimary: onSurfaceDark,
    surfaceContainerHighest: baseDark,
    onSurfaceVariant: onSurfaceDark,
    surface: surfaceDark,
    onSurface: onSurfaceDark,
    error: redDark,
    onError: onSurfaceDark,
  );
}
