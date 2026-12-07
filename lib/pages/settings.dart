import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:syncards/pages/settings/about.dart';
import 'package:syncards/pages/settings/licenses.dart';
import 'package:syncards/utils/colors/mod.dart';
import 'package:syncards/utils/route.dart';
import 'package:syncards/utils/settings.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final p = Provider.of<Settings>(context, listen: true);
    final b = MediaQuery.platformBrightnessOf(context);
    final t = SyncardsAppTheme(s: p, platformMode: b);

    return ListView(
      children: [
        ListTile(
          leading: const Icon(Icons.info),
          title: const Text('About SynCards'),
          onTap: () => pagePush(context, (context) => const AboutPage()),
        ),

        ListTile(
          leading: const Icon(Icons.local_police_rounded),
          title: const Text('Licenses'),
          onTap: () => pagePush(context, (context) => const LicensesPage()),
        ),

        const Divider(thickness: 5),

        ListTile(
          leading: Icon(
            t.mode_() == .dark ? Icons.dark_mode : Icons.light_mode,
          ),
          title: const Text('App Mode'),
        ),
        RadioGroup<ThemeMode>(
          groupValue: p.mode,
          onChanged: (mode) {
            if (mode != null) p.mode = mode;
          },
          child: const Column(
            children: [
              RadioListTile<ThemeMode>(value: .system, title: Text('System')),
              RadioListTile<ThemeMode>(value: .light, title: Text('Light')),
              RadioListTile<ThemeMode>(value: .dark, title: Text('Dark')),
            ],
          ),
        ),

        const Divider(thickness: 5),

        ListTile(
          leading: Container(
            width: 27,
            height: 27,
            decoration: BoxDecoration(
              color: t.color_(p.color),
              shape: BoxShape.circle,
            ),
          ),
          title: const Text('Accent Color'),
        ),
        Padding(
          padding: const .symmetric(horizontal: 16, vertical: 8),
          child: Row(
            mainAxisAlignment: .start,
            spacing: 20,

            children: SyncardsColor.values
                .map(
                  (c) => GestureDetector(
                    onTap: () => p.color = c,
                    child: Container(
                      width: 36,
                      height: 36,
                      decoration: BoxDecoration(
                        color: t.color_(c),
                        shape: BoxShape.circle,
                        border: p.color == c
                            ? Border.all(color: Colors.white, width: 3)
                            : null,
                      ),
                    ),
                  ),
                )
                .toList(),
          ),
        ),

        const Divider(thickness: 5),

        const ListTile(title: Text('App Theme')),
        RadioGroup<SyncardsTheme>(
          groupValue: p.theme,
          onChanged: (theme) {
            if (theme != null) p.theme = theme;
          },
          child: const Column(
            children: [
              RadioListTile<SyncardsTheme>(
                value: .gruvbox,
                title: Text('Gruvbox'),
              ),
              RadioListTile<SyncardsTheme>(
                value: .catpuccin,
                title: Text('Catpuccin'),
              ),
              RadioListTile<SyncardsTheme>(
                value: .dracula,
                title: Text('Dracula'),
              ),
              RadioListTile<SyncardsTheme>(value: .nord, title: Text('Nord')),
              RadioListTile<SyncardsTheme>(
                value: .onedark,
                title: Text('One Dark (always dark)'),
              ),
              RadioListTile<SyncardsTheme>(
                value: .solarized,
                title: Text('Solarized'),
              ),
              RadioListTile<SyncardsTheme>(
                value: .tokyonight,
                title: Text('Tokyo Day/Night'),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
