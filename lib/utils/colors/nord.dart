import 'package:material_ui/material_ui.dart';
import 'package:syncards/utils/colors/mod.dart';

// https://www.nordtheme.com/docs/colors-and-palettes

final redDark = const Color(0xffbf616a);
final yellowDark = const Color(0xffebcb8b);
final greenDark = const Color(0xffaebe8c);
final blueDark = const Color(0xff88c0d0);
final violetDark = const Color(0xffb48ead);

final baseDark = const Color(0xff2e3440);
final surfaceDark = const Color(0xff3b4252);
final onSurfaceDark = const Color(0xffeceff4);

final redLight = const Color(0xffbf616a);
final yellowLight = const Color(0xffebcb8b);
final greenLight = const Color(0xffaebe8c);
final blueLight = const Color(0xff5e81ac);
final violetLight = const Color(0xffb48ead);

final baseLight = const Color(0xffd8dee9);
final surfaceLight = const Color(0xffeceff4);
final onSurfaceLight = const Color(0xff3b4252);

Color color(Brightness mode, SyncardsColor color) {
  return switch (color) {
    .red => (mode == .dark) ? redDark : redLight,
    .yellow => (mode == .dark) ? yellowDark : yellowLight,
    .green => (mode == .dark) ? greenDark : greenLight,
    .blue => (mode == .dark) ? blueDark : blueLight,
    .violet => (mode == .dark) ? violetDark : violetLight,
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
    error: (mode == .dark) ? redDark : redLight,
    onError: (mode == .dark) ? onSurfaceDark : onSurfaceLight,
  );
}
