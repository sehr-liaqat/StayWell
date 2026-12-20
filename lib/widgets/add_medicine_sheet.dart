import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../core/app_colors.dart';
import '../models/medicine.dart';
import '../providers/medicine_provider.dart';

/// Opens the Add (existing == null) or Edit bottom sheet.
Future<void> showMedicineSheet(BuildContext context, {Medicine? existing}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    builder: (_) => _MedicineForm(existing: existing),
  );
}

class _MedicineForm extends StatefulWidget {
  final Medicine? existing;
  const _MedicineForm({this.existing});

  @override
  State<_MedicineForm> createState() => _MedicineFormState();
}

class _MedicineFormState extends State<_MedicineForm> {
  static const _letters = ['M', 'T', 'W', 'T', 'F', 'S', 'S'];
  static const _names = [
    'Monday', 'Tuesday', 'Wednesday', 'Thursday',
    'Friday', 'Saturday', 'Sunday'
  ];

  final _name = TextEditingController();
  final _dose = TextEditingController();
  final _note = TextEditingController();
  TimeOfDay? _time;
  Set<int> _days = {1, 2, 3, 4, 5, 6, 7};
  bool _submitted = false;

  bool get _isEdit => widget.existing != null;

  @override
  void initState() {
    super.initState();
    final m = widget.existing;
    if (m != null) {
      _name.text = m.name;
      _dose.text = m.dose;
      _note.text = m.note;
      _time = TimeOfDay(hour: m.hour, minute: m.minute);
      _days = m.days.toSet();
    }
  }

  @override
  void dispose() {
    _name.dispose();
    _dose.dispose();
    _note.dispose();
    super.dispose();
  }

  Future<void> _pickTime() async {
    final t = await showTimePicker(
      context: context,
      initialTime: _time ?? TimeOfDay.now(),
    );
    if (t != null) setState(() => _time = t);
  }

  Future<void> _save() async {
    setState(() => _submitted = true);
    if (_name.text.trim().isEmpty || _time == null || _days.isEmpty) return;

    final nav = Navigator.of(context);
    final provider = context.read<MedicineProvider>();
    final dose = _dose.text.trim().isEmpty ? '1 tablet' : _dose.text.trim();
    final days = _days.toList()..sort();

    if (_isEdit) {
      await provider.updateMedicine(widget.existing!.copyWith(
        name: _name.text.trim(),
        dose: dose,
        hour: _time!.hour,
        minute: _time!.minute,
        days: days,
        note: _note.text.trim(),
      ));
    } else {
      await provider.addMedicine(
        name: _name.text.trim(),
        dose: dose,
        hour: _time!.hour,
        minute: _time!.minute,
        days: days,
        note: _note.text.trim(),
      );
    }
    nav.pop();
  }

  Future<void> _delete() async {
    final nav = Navigator.of(context);
    final provider = context.read<MedicineProvider>();
    final ok = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        title: const Text('Delete medicine?'),
        content: Text(
            '${widget.existing!.name} and its reminders will be removed.'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(c, false),
              child: const Text('Cancel')),
          TextButton(
            onPressed: () => Navigator.pop(c, true),
            child:
                const Text('Delete', style: TextStyle(color: AppColors.missed)),
          ),
        ],
      ),
    );
    if (ok == true) {
      await provider.deleteMedicine(widget.existing!.id);
      nav.pop();
    }
  }

  Widget _label(String text) => Padding(
        padding: const EdgeInsets.only(bottom: 6),
        child: Text(text, style: Theme.of(context).textTheme.labelMedium),
      );

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    final nameError = _submitted && _name.text.trim().isEmpty
        ? 'Please enter the medicine name'
        : null;
    final timeError =
        _submitted && _time == null ? 'Please choose a time' : null;
    final daysError =
        _submitted && _days.isEmpty ? 'Select at least one day' : null;

    return SizedBox(
      height: MediaQuery.of(context).size.height * 0.92,
      child: Padding(
        padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
        child: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(_isEdit ? 'Edit Medicine' : 'Add Medicine',
                              style: t.headlineLarge),
                        ),
                        IconButton(
                          tooltip: 'Close',
                          onPressed: () => Navigator.pop(context),
                          style: IconButton.styleFrom(
                            backgroundColor: AppColors.chipOff,
                            foregroundColor: AppColors.textSecondary,
                            minimumSize: const Size(48, 48),
                          ),
                          icon: const Icon(Icons.close_rounded),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    _label('Medicine name'),
                    TextField(
                      controller: _name,
                      textCapitalization: TextCapitalization.words,
                      onChanged: (_) => setState(() {}),
                      decoration: InputDecoration(errorText: nameError),
                    ),
                    const SizedBox(height: 16),
                    _label('Dose'),
                    TextField(
                      controller: _dose,
                      decoration: const InputDecoration(hintText: '1 tablet'),
                    ),
                    const SizedBox(height: 16),
                    _label('Time'),
                    InkWell(
                      borderRadius: BorderRadius.circular(14),
                      onTap: _pickTime,
                      child: InputDecorator(
                        decoration: InputDecoration(
                          errorText: timeError,
                          suffixIcon: const Icon(Icons.schedule_rounded,
                              color: AppColors.primary),
                        ),
                        child: Text(
                          _time == null ? 'Select time' : _time!.format(context),
                          style: t.bodyLarge?.copyWith(
                              color: _time == null
                                  ? AppColors.textSecondary
                                  : AppColors.textPrimary),
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    _label('Repeat days'),
                    Row(
                      children: [
                        for (var i = 0; i < 7; i++) ...[
                          if (i > 0) const SizedBox(width: 4),
                          Expanded(
                            child: Semantics(
                              label: _names[i],
                              selected: _days.contains(i + 1),
                              button: true,
                              child: SizedBox(
                                height: 48,
                                child: Material(
                                  color: _days.contains(i + 1) ? AppColors.primary : AppColors.chipOff,
                                  borderRadius: BorderRadius.circular(14),
                                  child: InkWell(
                                    borderRadius: BorderRadius.circular(14),
                                    onTap: () => setState(() {
                                      final wd = i + 1;
                                      _days.contains(wd) ? _days.remove(wd) : _days.add(wd);
                                    }),
                                    child: Center(
                                      child: Text(
                                        _letters[i],
                                        style: t.labelLarge?.copyWith(
                                            color: _days.contains(i + 1)
                                                ? Colors.white
                                                : AppColors.textSecondary),
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                    if (daysError != null)
                      Padding(
                        padding: const EdgeInsets.only(top: 6),
                        child: Text(daysError,
                            style: t.labelMedium
                                ?.copyWith(color: AppColors.missed)),
                      ),
                    const SizedBox(height: 16),
                    _label('Note (optional)'),
                    TextField(
                      controller: _note,
                      minLines: 3,
                      maxLines: 3,
                      decoration: const InputDecoration(hintText: 'Add a note'),
                    ),
                  ],
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  FilledButton(
                      onPressed: _save, child: const Text('Save Medicine')),
                  if (_isEdit)
                    TextButton.icon(
                      onPressed: _delete,
                      style: TextButton.styleFrom(
                        minimumSize: const Size.fromHeight(52),
                        foregroundColor: AppColors.missed,
                      ),
                      icon: const Icon(Icons.delete_outline_rounded),
                      label: Text('Delete Medicine',
                          style: t.labelLarge
                              ?.copyWith(color: AppColors.missed)),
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
