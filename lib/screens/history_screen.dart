import 'dart:math' as math;
import 'package:material_ui/material_ui.dart';
import 'package:intl/intl.dart' hide TextDirection;
import 'package:provider/provider.dart';
import '../core/app_colors.dart';
import '../providers/medicine_provider.dart';
import '../widgets/empty_state.dart';

class HistoryScreen extends StatefulWidget {
  const HistoryScreen({super.key});

  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen> {
  static DateTime _today() {
    final n = DateTime.now();
    return DateTime(n.year, n.month, n.day);
  }

  DateTime _selected = _today();

  @override
  Widget build(BuildContext context) {
    final p = context.watch<MedicineProvider>();
    final t = Theme.of(context).textTheme;
    final today = _today();
    final days =
        List.generate(7, (i) => today.subtract(Duration(days: 6 - i)));

    return SafeArea(
      bottom: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 24, 20, 0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('History', style: t.headlineLarge),
            const SizedBox(height: 16),
            if (p.medicines.isEmpty)
              const Expanded(
                child: Center(
                  child: EmptyState(
                    icon: Icons.history_rounded,
                    title: 'No history yet',
                    message: 'Taken and missed doses will appear here.',
                  ),
                ),
              )
            else
              Expanded(child: _content(context, p, days)),
          ],
        ),
      ),
    );
  }

  Widget _content(BuildContext context, MedicineProvider p, List<DateTime> days) {
    final t = Theme.of(context).textTheme;
    final summary = p.weekSummary();
    final doses = p.dosesForDay(_selected);
    final percent = summary.total == 0
        ? 0
        : (summary.taken * 100 / summary.total).round();

    return ListView(
      padding: const EdgeInsets.only(bottom: 56),
      children: [
        Row(
          children: [
            for (var i = 0; i < days.length; i++) ...[
              if (i > 0) const SizedBox(width: 6),
              Expanded(
                child: SizedBox(
                  height: 76,
                  child: Material(
                    color: days[i] == _selected ? AppColors.primary : AppColors.surface,
                    elevation: days[i] == _selected ? 0 : 1,
                    shadowColor: const Color(0x1A0F172A),
                    borderRadius: BorderRadius.circular(16),
                    child: InkWell(
                      borderRadius: BorderRadius.circular(16),
                      onTap: () => setState(() => _selected = days[i]),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            DateFormat('EEE').format(days[i]),
                            style: t.labelMedium?.copyWith(
                                color: days[i] == _selected
                                    ? Colors.white
                                    : AppColors.textSecondary),
                          ),
                          Text(
                            '${days[i].day}',
                            style: t.labelLarge?.copyWith(
                                color: days[i] == _selected
                                    ? Colors.white
                                    : AppColors.textPrimary),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ],
        ),
        const SizedBox(height: 20),
        Material(
          color: AppColors.surface,
          elevation: 2,
          shadowColor: const Color(0x1A0F172A),
          borderRadius: BorderRadius.circular(20),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  summary.total == 0
                      ? 'This week: no doses yet'
                      : 'This week: ${summary.taken} of ${summary.total} doses taken ($percent%)',
                  style: t.bodyLarge?.copyWith(fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 12),
                ClipRRect(
                  borderRadius: BorderRadius.circular(5),
                  child: LinearProgressIndicator(
                    value: summary.total == 0 ? 0 : summary.taken / summary.total,
                    minHeight: 10,
                    backgroundColor: AppColors.tileTint,
                    valueColor: const AlwaysStoppedAnimation(AppColors.primary),
                  ),
                ),
              ],
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.only(top: 24, bottom: 12),
          child: Text(DateFormat('EEEE, d MMMM').format(_selected),
              style: t.titleLarge),
        ),
        if (doses.isEmpty)
          Text('No doses on this day.',
              style: t.bodyLarge?.copyWith(color: AppColors.textSecondary))
        else
          ...doses.map((d) => _HistoryRow(dose: d)),
      ],
    );
  }
}

class _HistoryRow extends StatelessWidget {
  final DoseItem dose;
  const _HistoryRow({required this.dose});

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    final m = dose.medicine;

    Color bg;
    Color fg;
    IconData icon;
    String label;
    switch (dose.status) {
      case DoseStatus.taken:
        bg = AppColors.takenBg;
        fg = AppColors.taken;
        icon = Icons.check_rounded;
        label = 'Taken';
      case DoseStatus.missed:
        bg = AppColors.missedBg;
        fg = AppColors.missed;
        icon = Icons.close_rounded;
        label = 'Missed';
      case DoseStatus.upcoming:
        bg = AppColors.amber;
        fg = AppColors.textPrimary;
        icon = Icons.schedule_rounded;
        label = 'Upcoming';
    }

    final nameStyle = t.bodyLarge?.copyWith(fontWeight: FontWeight.w600);
    final pillTextStyle =
        t.labelMedium?.copyWith(color: fg, fontWeight: FontWeight.w600);
    final caption = '${m.dose} · ${m.timeLabel}';

    final tile = Container(
      width: 48,
      height: 48,
      decoration: BoxDecoration(
          color: AppColors.tileTint, borderRadius: BorderRadius.circular(14)),
      child: const Icon(Icons.medication_rounded, color: AppColors.primary),
    );

    final pill = Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      decoration:
          BoxDecoration(color: bg, borderRadius: BorderRadius.circular(999)),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 16, color: fg),
          const SizedBox(width: 4),
          Text(label, style: pillTextStyle),
        ],
      ),
    );

    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Material(
        color: AppColors.surface,
        elevation: 2,
        shadowColor: const Color(0x1A0F172A),
        borderRadius: BorderRadius.circular(20),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: LayoutBuilder(
            builder: (context, c) {
              final scaler = MediaQuery.textScalerOf(context);
              double w(String s, TextStyle? style) {
                final tp = TextPainter(
                  text: TextSpan(text: s, style: style),
                  maxLines: 1,
                  textDirection: TextDirection.ltr,
                  textScaler: scaler,
                )..layout();
                return tp.width;
              }

              final pillWidth = w(label, pillTextStyle) + 12 + 12 + 16 + 4;
              final needed = math.max(
                  w(m.name, nameStyle), w(caption, t.labelMedium));
              final available = c.maxWidth - 48 - 12 - 8 - pillWidth;

              final info = Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(m.name,
                      style: nameStyle,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis),
                  Text(caption,
                      style: t.labelMedium,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis),
                ],
              );

              if (needed <= available) {
                return Row(
                  children: [
                    tile,
                    const SizedBox(width: 12),
                    Expanded(child: info),
                    const SizedBox(width: 8),
                    pill,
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
                  Padding(
                    padding: const EdgeInsets.only(left: 60),
                    child: pill,
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}
