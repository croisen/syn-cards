import 'package:material_ui/material_ui.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:provider/provider.dart';

class AboutPage extends StatelessWidget {
  const AboutPage({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final info = context.read<PackageInfo>();

    return Scaffold(
      appBar: AppBar(title: const Text('About SynCards')),
      body: SingleChildScrollView(
        padding: const .all(20),
        child: Center(
          child: Column(
            spacing: 10,
            children: [
              const Icon(Icons.style, size: 60),
              Text('SynCards', style: theme.textTheme.headlineLarge),
              Text(
                'A flashcard-style practice app for learning programming language syntax through short, focused coding exercises',
                style: theme.textTheme.bodyLarge,
              ),
              const ListTile(
                leading: Icon(Icons.layers_outlined),
                titleAlignment: .top,
                title: Text('Technology Stack'),
                subtitle: Column(
                  mainAxisAlignment: .start,
                  crossAxisAlignment: .start,
                  children: [
                    Text(
                      'Flutter and Dart build the cross-platform interface for mobile and web',
                    ),
                    Text(
                      'Rust powers the exercise generation and code checking logic',
                    ),
                    Text('Flutter Rust Bridge connects the Rust code to Dart'),
                    Text(
                      'SQLite stores practice decks and learning progress locally',
                    ),
                    Text('Shared Preferences stores settings'),
                  ],
                ),
              ),
              const ListTile(
                leading: Icon(Icons.code),
                titleAlignment: .top,
                title: Text('How it was made'),
                subtitle: Column(
                  mainAxisAlignment: .start,
                  crossAxisAlignment: .start,
                  children: [
                    Text(
                      'SynCards was developed as a learning and research project',
                    ),
                    Text('Exercises cover Java, Rust, and SQL syntax'),
                    Text(
                      'The checking logic written in Rust compares it with the exercise requirements and returns a grade that is used by the FSRS algorithm to schedule reviews',
                    ),
                  ],
                ),
              ),
              const ListTile(
                leading: Icon(Icons.privacy_tip),
                titleAlignment: .top,
                title: Text('Data and Privacy'),
                subtitle: Column(
                  mainAxisAlignment: .start,
                  crossAxisAlignment: .start,
                  children: [
                    Text(
                      'The app does not ask or store account or personal profile details',
                    ),
                    Text(
                      'The app saves deck names, language, concepts, exercise review dates, and the FSRS memory state via SQLite',
                    ),
                    Text(
                      'The app saves theme information via Shared Preferences',
                    ),
                    Text(
                      'Code typed for an exercise is checked locally and is not sent anywhere else.',
                    ),
                  ],
                ),
              ),

              Text(
                'SynCards • Version ${info.version} build ${info.buildNumber}',
              ),
            ],
          ),
        ),
      ),
    );
  }
}
