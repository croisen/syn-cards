import 'package:material_ui/material_ui.dart';
import 'package:syncards/utils/licenses.g.dart' as l;
import 'package:syncards/utils/route.dart';

final licenses = [l.thisPackage, ...l.dependencies];

class LicensesPage extends StatelessWidget {
  const LicensesPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Center(child: Text('Licenses'))),
      body: ListView.builder(
        itemCount: licenses.length,
        itemBuilder: (ctx, i) {
          final package = licenses[i];
          return Container(
            margin: const .all(16),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(12.0),
            ),
            child: ListTile(
              contentPadding: const .all(15),
              title: package.version != null
                  ? Text('${package.name} v${package.version}')
                  : Text(package.name),
              subtitle: Column(
                mainAxisAlignment: .start,
                crossAxisAlignment: .stretch,
                children: [
                  package.spdxIdentifiers.isNotEmpty
                      ? Text('${package.spdxIdentifiers}')
                      : const Text('No licenses found'),
                  package.description.isNotEmpty
                      ? Text(package.description, textAlign: .justify)
                      : const Text('No description found'),
                ],
              ),
              onTap: () =>
                  pagePush(context, (context) => _LicensePage(p: package)),
            ),
          );
        },
      ),
    );
  }
}

class _LicensePage extends StatelessWidget {
  final l.Package p;

  const _LicensePage({required this.p});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      backgroundColor: theme.colorScheme.surfaceContainerHigh,
      appBar: AppBar(
        backgroundColor: theme.colorScheme.inversePrimary,
        title: Center(child: Text(p.name)),
      ),
      body: SingleChildScrollView(
        padding: const .all(16),
        child: Column(children: [Text(p.license ?? 'No license')]),
      ),
    );
  }
}
