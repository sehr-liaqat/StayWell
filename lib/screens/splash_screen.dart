import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import '../core/app_colors.dart';

class SplashScreen extends StatefulWidget {
  final VoidCallback onDone;
  const SplashScreen({super.key, required this.onDone});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c;
  late final Animation<double> _capsule;
  late final Animation<double> _badge;
  late final Animation<double> _text;

  @override
  void initState() {
    super.initState();
    _c = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 3200));
    _capsule = CurvedAnimation(
        parent: _c,
        curve: const Interval(0.0, 0.30, curve: Curves.easeOutBack));
    _badge = CurvedAnimation(
        parent: _c,
        curve: const Interval(0.28, 0.55, curve: Curves.elasticOut));
    _text = CurvedAnimation(
        parent: _c, curve: const Interval(0.45, 0.72, curve: Curves.easeOut));
    _c.addStatusListener((s) {
      if (s == AnimationStatus.completed) widget.onDone();
    });
    // Start only after the first frame is painted, so the animation is never skipped.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _c.forward();
    });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    precacheImage(
        const AssetImage('assets/images/splash_capsule.png'), context);
    precacheImage(const AssetImage('assets/images/splash_badge.png'), context);
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  Widget _circle(double size) => Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: AppColors.mint.withValues(alpha: 0.08),
        ),
      );

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        backgroundColor: AppColors.primary,
        body: Stack(
          children: [
            Positioned(right: -120, top: -120, child: _circle(320)),
            Positioned(left: -140, bottom: -140, child: _circle(360)),
            Center(
              child: AnimatedBuilder(
                animation: _c,
                builder: (context, _) {
                  final cap = _capsule.value;
                  final bd = _badge.value;
                  final tx = _text.value.clamp(0.0, 1.0);
                  return Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      SizedBox(
                        width: 220,
                        height: 220,
                        child: Stack(
                          children: [
                            Opacity(
                              opacity: cap.clamp(0.0, 1.0),
                              child: Transform.rotate(
                                angle: (1 - cap) * -0.6,
                                child: Transform.scale(
                                  scale: 0.5 + 0.5 * cap,
                                  child: Image.asset(
                                      'assets/images/splash_capsule.png',
                                      width: 220,
                                      height: 220),
                                ),
                              ),
                            ),
                            Opacity(
                              opacity: bd.clamp(0.0, 1.0),
                              child: Transform.scale(
                                scale: bd,
                                alignment: const Alignment(0.362, 0.253),
                                child: Image.asset(
                                    'assets/images/splash_badge.png',
                                    width: 220,
                                    height: 220),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 28),
                      Opacity(
                        opacity: tx,
                        child: Transform.translate(
                          offset: Offset(0, 16 * (1 - tx)),
                          child: Column(
                            children: [
                              Text('StayWell',
                                  style: t.headlineLarge
                                      ?.copyWith(color: Colors.white)),
                              const SizedBox(height: 4),
                              Text('Care that reminds you.',
                                  style: t.bodyLarge?.copyWith(
                                      color: Colors.white
                                          .withValues(alpha: 0.85))),
                            ],
                          ),
                        ),
                      ),
                    ],
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
