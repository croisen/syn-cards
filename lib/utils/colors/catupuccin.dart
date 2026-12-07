import 'package:material_ui/material_ui.dart';
import 'package:syncards/utils/colors/mod.dart';

// https://catppuccin.com/palette/

final redDark = const Color(0xfff38ba8);
final yellowDark = const Color(0xfff9e2af);
final greenDark = const Color(0xffa6e3a1);
final blueDark = const Color(0xff89b4fa);
final violetDark = const Color(0xffcba6f7);

final baseDark = const Color(0xff1e1e2e);
final surfaceDark = const Color(0xff313244);
final onSurfaceDark = const Color(0xffcdd6f4);

final redLight = const Color(0xffd20f39);
final yellowLight = const Color(0xffdf8e1d);
final greenLight = const Color(0xff40a02b);
final blueLight = const Color(0xff1e66f5);
final violetLight = const Color(0xff8839ef);

final baseLight = const Color(0xffeff1f5);
final surfaceLight = const Color(0xffccd0da);
final onSurfaceLight = const Color(0xff4f4f8d);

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
