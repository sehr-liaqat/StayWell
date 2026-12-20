import 'dart:math' as math;
import 'package:material_ui/material_ui.dart';
import 'package:intl/intl.dart' hide TextDirection;
import '../core/app_colors.dart';
import '../providers/medicine_provider.dart';

class MedicineCard extends StatelessWidget {
  final DoseItem dose;
  final VoidCallback onTaken;
  final VoidCallback onTap;

  const MedicineCard({
    super.key,
    required this.dose,
    required this.onTaken,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    switch (dose.status) {
      case DoseStatus.taken:
        return _taken(context);
      case DoseStatus.missed:
        return _missed(context);
      case DoseStatus.upcoming:
        return _upcoming(context);
    }
  }

  Widget _shell({required Color color, required Widget child}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Material(
        color: color,
        elevation: 2,
        shadowColor: const Color(0x1A0F172A),
        borderRadius: BorderRadius.circular(20),
        child: InkWell(
          borderRadius: BorderRadius.circular(20),
          onTap: onTap,
          child: Padding(padding: const EdgeInsets.all(16), child: child),
        ),
      ),
    );
  }

  Widget _tile(Color bg, Color fg, IconData icon) {
    return Container(
      width: 48,
      height: 48,
      decoration:
          BoxDecoration(color: bg, borderRadius: BorderRadius.circular(14)),
      child: Icon(icon, color: fg, size: 24),
    );
  }

  TextStyle _nameStyle(BuildContext c) => Theme.of(c)
      .textTheme
      .bodyLarge!
      .copyWith(fontWeight: FontWeight.w600);

  Widget _upcoming(BuildContext context) {
    final t = Theme.of(context).textTheme;
    final m = dose.medicine;

    final tile = _tile(
        AppColors.upcomingBg, AppColors.primary, Icons.medication_rounded);

    final chip = Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 2),
      decoration: BoxDecoration(
        color: AppColors.amber,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.schedule_rounded,
              size: 16, color: AppColors.textPrimary),
          const SizedBox(width: 4),
          Text(
            m.timeLabel,
            style: t.labelMedium?.copyWith(
                color: AppColors.textPrimary, fontWeight: FontWeight.w600),
          ),
        ],
      ),
    );

    final takenButton = FilledButton(
      onPressed: onTaken,
      style: FilledButton.styleFrom(
        minimumSize: const Size(96, 48),
        padding: const EdgeInsets.symmetric(horizontal: 16),
      ),
      child: const Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.check_rounded, size: 22),
          SizedBox(width: 6),
          Text('Taken'),
        ],
      ),
    );

    return _shell(
      color: AppColors.surface,
      child: LayoutBuilder(
        builder: (context, c) {
          final scaler = MediaQuery.textScalerOf(context);
          double textWidth(String s, TextStyle? style) {
            final tp = TextPainter(
              text: TextSpan(text: s, style: style),
              maxLines: 1,
              textDirection: TextDirection.ltr,
              textScaler: scaler,
            )..layout();
            return tp.width;
          }

          // Widest piece of text that must fit beside the button.
          final needed = [
            textWidth(m.name, _nameStyle(context)),
            textWidth(m.dose, t.labelMedium),
            100.0, // time chip
          ].reduce(math.max);

          const buttonWidth = 112.0;
          final sideTextWidth = c.maxWidth - 48 - 12 - 12 - buttonWidth;
          final sideBySide = needed <= sideTextWidth;

          final info = Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(m.name,
                  style: _nameStyle(context),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis),
              Text(m.dose,
                  style: t.labelMedium,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis),
              const SizedBox(height: 4),
              chip,
            ],
          );

          if (sideBySide) {
            return Row(
              children: [
                tile,
                const SizedBox(width: 12),
                Expanded(child: info),
                const SizedBox(width: 12),
                takenButton,
              ],
            );
          }

          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  tile,
                  const SizedBox(width: 12),
                  Expanded(child: info),
                ],
              ),
              const SizedBox(height: 12),
              SizedBox(width: double.infinity, child: takenButton),
            ],
          );
        },
      ),
    );
  }

  Widget _taken(BuildContext context) {
    final t = Theme.of(context).textTheme;
    final m = dose.medicine;
    final at = dose.takenAt ?? dose.scheduledAt;
    return _shell(
      color: AppColors.takenBg,
      child: Row(
        children: [
          _tile(AppColors.taken, Colors.white, Icons.check_rounded),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(m.name, style: _nameStyle(context), maxLines: 2, overflow: TextOverflow.ellipsis),
                Text(
                  'Taken at ${DateFormat('h:mm a').format(at)}',
                  style: t.labelMedium?.copyWith(
                      color: AppColors.taken, fontWeight: FontWeight.w600),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _missed(BuildContext context) {
    final t = Theme.of(context).textTheme;
    final m = dose.medicine;
    return _shell(
      color: AppColors.missedBg,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              _tile(AppColors.missed, Colors.white, Icons.close_rounded),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(m.name, style: _nameStyle(context), maxLines: 2, overflow: TextOverflow.ellipsis),
                    Text('${m.dose} · ${m.timeLabel}',
                        style: t.labelMedium
                            ?.copyWith(color: AppColors.textPrimary)),
                  ],
                ),
              ),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text('Missed',
                    style: t.labelMedium?.copyWith(
                        color: AppColors.missed, fontWeight: FontWeight.w600)),
              ),
            ],
          ),
          const SizedBox(height: 4),
          TextButton(
            onPressed: onTaken,
            style: TextButton.styleFrom(
              minimumSize: const Size(48, 48),
              padding: EdgeInsets.zero,
              foregroundColor: AppColors.primaryDark,
            ),
            child: Text(
              'Mark as taken',
              style: t.labelLarge?.copyWith(
                  color: AppColors.primaryDark,
                  decoration: TextDecoration.underline),
            ),
          ),
        ],
      ),
    );
  }
}
