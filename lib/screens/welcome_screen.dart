import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../core/app_colors.dart';
import '../providers/medicine_provider.dart';
import '../services/notification_service.dart';

class WelcomeScreen extends StatefulWidget {
  const WelcomeScreen({super.key});

  @override
  State<WelcomeScreen> createState() => _WelcomeScreenState();
}

class _WelcomeScreenState extends State<WelcomeScreen> {
  final _controller = TextEditingController();
  bool _busy = false;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _continue() async {
    setState(() => _busy = true);
    final provider = context.read<MedicineProvider>();
    final name = _controller.text.trim();
    await NotificationService.requestPermissions();
    await provider.setUserName(name); // app switches to Home automatically
  }

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    return Scaffold(
      body: Stack(
        children: [
          Positioned(
            top: -210,
            left: 0,
            right: 0,
            height: 440,
            child: OverflowBox(
              maxWidth: 440,
              child: Container(
                width: 440,
                height: 440,
                decoration: const BoxDecoration(
                    color: AppColors.tileTint, shape: BoxShape.circle),
              ),
            ),
          ),
          SafeArea(
            child: LayoutBuilder(
              builder: (context, c) => SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: ConstrainedBox(
                  constraints: BoxConstraints(minHeight: c.maxHeight),
                  child: IntrinsicHeight(
                    child: Column(
                      children: [
                        const SizedBox(height: 104),
                        Container(
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(28),
                            boxShadow: const [
                              BoxShadow(
                                  color: Color(0x4D0F766E),
                                  blurRadius: 28,
                                  offset: Offset(0, 12)),
                            ],
                          ),
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(28),
                            child: Image.asset('assets/images/logo.png',
                                width: 120, height: 120),
                          ),
                        ),
                        const SizedBox(height: 24),
                        Text('StayWell',
                            style: t.headlineLarge
                                ?.copyWith(color: AppColors.primaryDark)),
                        const SizedBox(height: 4),
                        Text('Care that reminds you.',
                            style: t.bodyLarge
                                ?.copyWith(color: AppColors.textSecondary)),
                        const Spacer(),
                        Align(
                          alignment: Alignment.centerLeft,
                          child: Padding(
                            padding: const EdgeInsets.only(bottom: 6),
                            child: Text('Your name', style: t.labelMedium),
                          ),
                        ),
                        TextField(
                          controller: _controller,
                          textCapitalization: TextCapitalization.words,
                          textInputAction: TextInputAction.done,
                        ),
                        const SizedBox(height: 20),
                        ValueListenableBuilder<TextEditingValue>(
                          valueListenable: _controller,
                          builder: (context, value, _) => FilledButton(
                            onPressed: value.text.trim().isEmpty || _busy
                                ? null
                                : _continue,
                            child: const Text('Continue'),
                          ),
                        ),
                        const SizedBox(height: 48),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
