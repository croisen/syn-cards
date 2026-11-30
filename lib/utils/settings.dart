import 'package:syncards/utils/colors/mod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

class Settings extends ChangeNotifier {
  late SharedPreferences p;
  final String kmode = 'mode';
  final String kcolor = 'color';
  final String ktheme = 'theme';

  Future<void> init() async {
    p = await SharedPreferences.getInstance();
    _mode = ThemeMode.values[p.getInt(kmode) ?? 0];
    _color = SyncardsColor.values[p.getInt(kcolor) ?? 2];
    _theme = SyncardsTheme.values[p.getInt(ktheme) ?? 2];
  }

  ThemeMode _mode = .system;
  ThemeMode get mode => _mode;
  set mode(ThemeMode m) => _saveMode(m);
  void _saveMode(ThemeMode m) async {
    _mode = m;
    await p.setInt(kmode, _mode.index);
    notifyListeners();
  }

  SyncardsColor _color = .green;
  SyncardsColor get color => _color;
  set color(SyncardsColor c) => _saveColor(c);
  void _saveColor(SyncardsColor c) async {
    _color = c;
    await p.setInt(kcolor, _color.index);
    notifyListeners();
  }

  SyncardsTheme _theme = .catpuccin;
  SyncardsTheme get theme => _theme;
  set theme(SyncardsTheme t) => _saveTheme(t);
  void _saveTheme(SyncardsTheme t) async {
    _theme = t;
    await p.setInt(ktheme, _theme.index);
    notifyListeners();
  }
}
