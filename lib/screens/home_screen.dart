import 'dart:math' as math;
import 'package:material_ui/material_ui.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../core/app_colors.dart';
import '../providers/medicine_provider.dart';
import '../widgets/add_medicine_sheet.dart';
import '../widgets/empty_state.dart';
import '../widgets/medicine_card.dart';
import 'history_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _tab = 0;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
        index: _tab,
        children: const [TodayTab(), HistoryScreen()],
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerDocked,
      floatingActionButton: _AddButton(
        onTap: () => showMedicineSheet(context),
      ),
      bottomNavigationBar: _NavBar(
        index: _tab,
        onChanged: (i) => setState(() => _tab = i),
      ),
    );
  }
}

class _AddButton extends StatelessWidget {
  final VoidCallback onTap;
  const _AddButton({required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: 'Add medicine',
      button: true,
      child: Container(
        width: 72,
        height: 72,
        decoration: const BoxDecoration(
            color: AppColors.background, shape: BoxShape.circle),
        padding: const EdgeInsets.all(6),
        child: Material(
          color: AppColors.primary,
          shape: const CircleBorder(),
          elevation: 3,
          child: InkWell(
            customBorder: const CircleBorder(),
            onTap: onTap,
            child: const Icon(Icons.add_rounded, color: Colors.white, size: 30),
          ),
        ),
      ),
    );
  }
}

class _NavBar extends StatelessWidget {
  final int index;
  final ValueChanged<int> onChanged;
  const _NavBar({required this.index, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    final bottom = MediaQuery.of(context).padding.bottom;
    return Container(
      height: 72 + bottom,
      padding: EdgeInsets.only(bottom: bottom),
      decoration: const BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
        boxShadow: [
          BoxShadow(
              color: Color(0x0F0F172A), blurRadius: 20, offset: Offset(0, -4)),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: Row(
          children: [
            Expanded(
              child: _NavItem(
                icon: Icons.event_available_rounded,
                label: 'Today',
                selected: index == 0,
                onTap: () => onChanged(0),
              ),
            ),
            const SizedBox(width: 84),
            Expanded(
              child: _NavItem(
                icon: Icons.history_rounded,
                label: 'History',
                selected: index == 1,
                onTap: () => onChanged(1),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _NavItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool selected;
  final VoidCallback onTap;
  const _NavItem({
    required this.icon,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final color = selected ? AppColors.primary : AppColors.textSecondary;
    return InkWell(
      onTap: onTap,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, color: color, size: 26),
          const SizedBox(height: 2),
          Text(
            label,
            style: Theme.of(context).textTheme.labelMedium?.copyWith(
                color: color,
                fontWeight: selected ? FontWeight.w600 : FontWeight.w500),
          ),
        ],
      ),
    );
  }
}

class TodayTab extends StatelessWidget {
  const TodayTab({super.key});

  String _greeting() {
    final h = DateTime.now().hour;
    if (h < 12) return 'Good morning';
    if (h < 17) return 'Good afternoon';
    return 'Good evening';
  }

  @override
  Widget build(BuildContext context) {
    final p = context.watch<MedicineProvider>();
    final t = Theme.of(context).textTheme;
    final now = DateTime.now();
    final doses = p.dosesForDay(now);
    final missed = doses.where((d) => d.status == DoseStatus.missed).toList();
    final upcoming =
        doses.where((d) => d.status == DoseStatus.upcoming).toList();
    final done = doses.where((d) => d.status == DoseStatus.taken).toList();

    List<Widget> section(String title, List<DoseItem> items) {
      if (items.isEmpty) return [];
      return [
        Padding(
          padding: const EdgeInsets.only(top: 24, bottom: 12),
          child: Text(title, style: t.titleLarge),
        ),
        ...items.map((d) => MedicineCard(
              dose: d,
              onTap: () => showMedicineSheet(context, existing: d.medicine),
              onTaken: () => p.markTaken(d.medicine, d.scheduledAt),
            )),
      ];
    }

    return SafeArea(
      bottom: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 24, 20, 0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(DateFormat('EEEE, d MMMM').format(now), style: t.labelMedium),
            Text('${_greeting()}, ${p.userName ?? ''}',
                style: t.headlineLarge),
            const SizedBox(height: 16),
            if (p.medicines.isEmpty)
              const Expanded(
                child: Center(
                  child: EmptyState(
                    icon: Icons.medication_rounded,
                    title: 'No medicines yet',
                    message: 'Tap the + button to add your first medicine.',
                  ),
                ),
              )
            else
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.only(bottom: 56),
                  children: [
                    if (doses.isNotEmpty)
                      _ProgressCard(taken: done.length, total: doses.length)
                    else
                      Padding(
                        padding: const EdgeInsets.only(top: 8),
                        child: Text('No doses scheduled for today.',
                            style: t.bodyLarge
                                ?.copyWith(color: AppColors.textSecondary)),
                      ),
                    ...section('Missed', missed),
                    ...section('Upcoming', upcoming),
                    ...section('Completed', done),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _ProgressCard extends StatelessWidget {
  final int taken;
  final int total;
  const _ProgressCard({required this.taken, required this.total});

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    return ClipRRect(
      borderRadius: BorderRadius.circular(20),
      child: Container(
        color: AppColors.primary,
        child: Stack(
          children: [
            Positioned(
              right: -30,
              top: -6,
              child: Transform.rotate(
                angle: -math.pi / 4,
                child: Container(
                  width: 150,
                  height: 56,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(28),
                    border: Border.all(
                        color: AppColors.mint.withValues(alpha: 0.4), width: 3),
                  ),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('$taken of $total doses taken today',
                      style: t.titleLarge?.copyWith(color: Colors.white)),
                  const SizedBox(height: 14),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(5),
                    child: LinearProgressIndicator(
                      value: total == 0 ? 0 : taken / total,
                      minHeight: 10,
                      backgroundColor: Colors.white.withValues(alpha: 0.22),
                      valueColor: const AlwaysStoppedAnimation(AppColors.mint),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
