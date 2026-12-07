import 'package:material_ui/material_ui.dart';
import 'package:syncards/utils/colors/mod.dart';

// https://pensieve.swijaya.me/solarized-selenized-cheatsheet

final redDark = const Color(0xffe0332e);
final yellowDark = const Color(0xffbb8801);
final greenDark = const Color(0xff8d9800);
final blueDark = const Color(0xff008dd1);
final violetDark = const Color(0xff5c73c4);

final baseDark = const Color(0xff002b36);
final surfaceDark = const Color(0xff003641);
final onSurfaceDark = const Color(0xfffff6e3);

final baseLight = const Color(0xfff0e7d5);
final surfaceLight = const Color(0xfffff6e3);
final onSurfaceLight = const Color(0xff003641);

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
    onPrimary: (mode == .light) ? onSurfaceDark : onSurfaceLight,
    surfaceContainerHighest: (mode == .dark) ? baseDark : baseLight,
    onSurfaceVariant: (mode == .dark) ? onSurfaceDark : onSurfaceLight,
    surface: (mode == .dark) ? surfaceDark : surfaceLight,
    onSurface: (mode == .dark) ? onSurfaceDark : onSurfaceLight,
    error: redDark,
    onError: (mode == .dark) ? onSurfaceDark : onSurfaceLight,
  );
}
