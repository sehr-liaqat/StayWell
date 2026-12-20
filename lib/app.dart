import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'core/app_theme.dart';
import 'providers/medicine_provider.dart';
import 'screens/home_screen.dart';
import 'screens/splash_screen.dart';
import 'screens/welcome_screen.dart';

class StayWellApp extends StatefulWidget {
  const StayWellApp({super.key});

  @override
  State<StayWellApp> createState() => _StayWellAppState();
}

class _StayWellAppState extends State<StayWellApp> {
  bool _splashDone = false;

  @override
  Widget build(BuildContext context) {
    final name = context.select<MedicineProvider, String?>((p) => p.userName);
    final loaded = context.select<MedicineProvider, bool>((p) => p.loaded);
    final showSplash = !_splashDone || !loaded;
    return MaterialApp(
      title: 'StayWell',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      home: AnimatedSwitcher(
        duration: const Duration(milliseconds: 400),
        child: showSplash
            ? SplashScreen(
                key: const ValueKey('splash'),
                onDone: () => setState(() => _splashDone = true),
              )
            : (name == null
                ? const WelcomeScreen(key: ValueKey('welcome'))
                : const HomeScreen(key: ValueKey('home'))),
      ),
    );
  }
}
