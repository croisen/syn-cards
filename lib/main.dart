import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:path/path.dart';
import 'package:path_provider/path_provider.dart';
import 'package:provider/provider.dart';
import 'package:sqflite_common_ffi_web/sqflite_ffi_web.dart';
import 'package:sqflite_ffi/sqflite_ffi.dart';
import 'package:syncards/pages/root.dart';
import 'package:syncards/rust/frb_generated.dart';
import 'package:syncards/utils/settings.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await RustLib.init();

  if (!kIsWeb) {
    final dir = await getApplicationSupportDirectory();
    await databaseFactory.setDatabasesPath(join(dir.path, 'syncards.db'));
  } else {
    databaseFactory = databaseFactoryFfiWeb;
    await databaseFactory.setDatabasesPath('syncards.db');
  }

  final info = await PackageInfo.fromPlatform();
  final settings = Settings();
  await settings.init();

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => settings),
        Provider.value(value: info),
      ],

      child: const SyncardsApp(),
    ),
  );
}
