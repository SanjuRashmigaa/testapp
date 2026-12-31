import 'package:material_ui/material_ui.dart';

import 'app.dart';
import 'services/firebase_config.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await FirebaseBootstrap.tryInitialize();
  runApp(const HelpriaApp());
}
