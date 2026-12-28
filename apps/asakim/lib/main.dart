import 'package:asakim/app/asakim_app.dart';
import 'package:asakim/app/boot.dart';
import 'package:asakim/core/ui.dart';
import 'package:asakim_data/asakim_data.dart';
import 'package:flutter/widgets.dart';
import 'package:hive_ce_flutter/hive_ce_flutter.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Hive.initFlutter('asakim');
  await boot(storage: await HiveStorage.open(), api: Api(siteUrl));
  runApp(const AsakimApp());
}
