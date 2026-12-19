import 'package:material_ui/material_ui.dart';

import 'app.dart';
import 'services/storage_service.dart';
import 'state/app_state.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final storage = await StorageService.create();
  final appState = await AppState.production(storage);
  await appState.initialize();
  runApp(SafeAlertApp(appState: appState));
}
