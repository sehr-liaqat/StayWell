import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'app.dart';
import 'providers/medicine_provider.dart';
import 'services/notification_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final provider = MedicineProvider();
  runApp(
    ChangeNotifierProvider<MedicineProvider>.value(
      value: provider,
      child: const StayWellApp(),
    ),
  );
  await NotificationService.init();
  await provider.load();
}
