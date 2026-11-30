import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:syncards/pages/home.dart';
import 'package:syncards/utils/colors/mod.dart';
import 'package:syncards/utils/settings.dart';

class SyncardsApp extends StatelessWidget {
  const SyncardsApp({super.key});

  @override
  Widget build(BuildContext context) {
    final p = Provider.of<Settings>(context, listen: true);
    final b = MediaQuery.platformBrightnessOf(context);
    final theme = SyncardsAppTheme(s: p, platformMode: b);

    return MaterialApp(
      title: 'Syncards',
      themeMode: p.mode,
      theme: theme.themeLight(),
      darkTheme: theme.themeDark(),
      home: const HomeScreen(),
    );
  }
}
