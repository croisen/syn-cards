import 'package:material_ui/material_ui.dart';
import 'package:syncards/utils/colors/mod.dart';

// https://draculatheme.com/spec

final redDark = const Color(0xffff5555);
final yellowDark = const Color(0xfff1fa8c);
final greenDark = const Color(0xff50fa7b);
final blueDark = const Color(0xff8be9fd);
final violetDark = const Color(0xffbd93f9);

final baseDark = const Color(0xff282a36);
final surfaceDark = const Color(0xff282a36);
final onSurfaceDark = const Color(0xfff8f8f2);

final redLight = const Color(0xffcb3a2a);
final yellowLight = const Color(0xff846e15);
final greenLight = const Color(0xff14710a);
final blueLight = const Color(0xff036a96);
final violetLight = const Color(0xff644ac9);

final baseLight = const Color(0xfffffbeb);
final surfaceLight = const Color(0xfffffbeb);
final onSurfaceLight = const Color(0xff1f1f1f);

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
