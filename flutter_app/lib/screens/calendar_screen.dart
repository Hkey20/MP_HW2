import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shamsi_date/shamsi_date.dart';
import '../core/utils/persian_utils.dart';
import '../data/models/campus_models.dart';
import '../providers/campus_providers.dart';
import '../widgets/jalali_date_picker.dart';

/// SCR_05_Calendar + Events Management
class CalendarScreen extends ConsumerStatefulWidget {
  const CalendarScreen({super.key});

  @override
  ConsumerState<CalendarScreen> createState() => _CalendarScreenState();
}

class _CalendarScreenState extends ConsumerState<CalendarScreen> {
  late Jalali _selectedJalali;

  @override
  void initState() {
    super.initState();
    _selectedJalali = Jalali.now();
  }

  void _shiftMonth(int delta) {
    final totalMonths =
        _selectedJalali.year * 12 + (_selectedJalali.month - 1) + delta;
    final targetYear = totalMonths ~/ 12;
    final targetMonth = (totalMonths % 12) + 1;
    final maxDays = Jalali(targetYear, targetMonth, 1).monthLength;
    final clampedDay =
        _selectedJalali.day > maxDays ? maxDays : _selectedJalali.day;
    setState(() {
      _selectedJalali = Jalali(targetYear, targetMonth, clampedDay);
    });
  }

  void _jumpToToday() {
    setState(() {
      _selectedJalali = Jalali.now();
    });
  }

  bool _sameJalaliDay(DateTime dt, int y, int m, int d) {
    final j = Jalali.fromDateTime(dt);
    return j.year == y && j.month == m && j.day == d;
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(campusProvider);
    final scheme = Theme.of(context).colorScheme;
    final today = Jalali.now();
    final selectedDateTime = _selectedJalali.toDateTime();
    final monthLength = _selectedJalali.monthLength;
    final firstWeekdayOffset =
        Jalali(_selectedJalali.year, _selectedJalali.month, 1).weekDay - 1;
    final totalCells = firstWeekdayOffset + monthLength;

    final dayEvents = state.events
        .where((e) => _sameJalaliDay(e.eventDate, _selectedJalali.year,
            _selectedJalali.month, _selectedJalali.day))
        .toList();

    final dayAssignments = state.assignments
        .where((a) => _sameJalaliDay(a.effectiveDeadline, _selectedJalali.year,
            _selectedJalali.month, _selectedJalali.day))
        .toList();

    final dayExams = state.exams
        .where((e) => _sameJalaliDay(e.examDate, _selectedJalali.year,
            _selectedJalali.month, _selectedJalali.day))
        .toList();

    final dayPhases = state.projects
        .expand((p) => p.phases.map((ph) => (project: p, phase: ph)))
        .where((entry) => _sameJalaliDay(entry.phase.deadline,
            _selectedJalali.year, _selectedJalali.month, _selectedJalali.day))
        .toList();

    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('تقویم دانشگاهی'),
            Text(
              '${PersianUtils.jalaliMonths[_selectedJalali.month - 1]} ${PersianUtils.toPersianDigits(_selectedJalali.year)}',
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ],
        ),
        actions: [
          if (_selectedJalali.year != today.year ||
              _selectedJalali.month != today.month ||
              _selectedJalali.day != today.day)
            TextButton(
              onPressed: _jumpToToday,
              child: const Text('امروز'),
            ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showAddEventSheet(context, selectedDateTime),
        icon: const Icon(Icons.add_rounded),
        label: const Text('ثبت رویداد'),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 88),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      IconButton(
                        tooltip: 'ماه قبل',
                        onPressed: () => _shiftMonth(-1),
                        icon: Directionality(
                          textDirection: TextDirection.ltr,
                          child: Icon(
                            Directionality.of(context) == TextDirection.rtl
                                ? Icons.chevron_right_rounded
                                : Icons.chevron_left_rounded,
                          ),
                        ),
                      ),
                      Text(
                        '${PersianUtils.jalaliMonths[_selectedJalali.month - 1]} ${PersianUtils.toPersianDigits(_selectedJalali.year)}',
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      IconButton(
                        tooltip: 'ماه بعد',
                        onPressed: () => _shiftMonth(1),
                        icon: Directionality(
                          textDirection: TextDirection.ltr,
                          child: Icon(
                            Directionality.of(context) == TextDirection.rtl
                                ? Icons.chevron_left_rounded
                                : Icons.chevron_right_rounded,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: PersianUtils.shortWeekDays
                        .map((d) => SizedBox(
                              width: 34,
                              child: Text(
                                d,
                                textAlign: TextAlign.center,
                                style: Theme.of(context).textTheme.bodySmall,
                              ),
                            ))
                        .toList(),
                  ),
                  const SizedBox(height: 10),
                  GridView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 7,
                      mainAxisSpacing: 6,
                      crossAxisSpacing: 6,
                    ),
                    itemCount: totalCells,
                    itemBuilder: (context, idx) {
                      if (idx < firstWeekdayOffset) {
                        return const SizedBox.shrink();
                      }
                      final day = idx - firstWeekdayOffset + 1;
                      final isSelected = _selectedJalali.day == day;
                      final isToday = today.year == _selectedJalali.year &&
                          today.month == _selectedJalali.month &&
                          today.day == day;

                      final hasItems = state.events.any((e) => _sameJalaliDay(
                              e.eventDate,
                              _selectedJalali.year,
                              _selectedJalali.month,
                              day)) ||
                          state.assignments.any((a) => _sameJalaliDay(
                              a.effectiveDeadline,
                              _selectedJalali.year,
                              _selectedJalali.month,
                              day)) ||
                          state.exams.any((ex) => _sameJalaliDay(
                              ex.examDate,
                              _selectedJalali.year,
                              _selectedJalali.month,
                              day)) ||
                          state.projects.any((p) => p.phases.any((ph) =>
                              _sameJalaliDay(ph.deadline, _selectedJalali.year,
                                  _selectedJalali.month, day)));

                      return InkWell(
                        onTap: () {
                          setState(() {
                            _selectedJalali = Jalali(
                              _selectedJalali.year,
                              _selectedJalali.month,
                              day,
                            );
                          });
                        },
                        borderRadius: BorderRadius.circular(10),
                        child: Container(
                          decoration: BoxDecoration(
                            color: isSelected
                                ? scheme.primary
                                : scheme.surfaceContainerHigh,
                            borderRadius: BorderRadius.circular(10),
                            border: isToday && !isSelected
                                ? Border.all(color: scheme.primary, width: 1.5)
                                : null,
                          ),
                          child: Stack(
                            alignment: Alignment.center,
                            children: [
                              Text(
                                PersianUtils.toPersianDigits(day),
                                style: TextStyle(
                                  color: isSelected
                                      ? scheme.onPrimary
                                      : scheme.onSurface,
                                  fontWeight: isSelected || isToday
                                      ? FontWeight.w700
                                      : FontWeight.w400,
                                ),
                              ),
                              if (hasItems)
                                Positioned(
                                  bottom: 4,
                                  child: Container(
                                    width: 5,
                                    height: 5,
                                    decoration: BoxDecoration(
                                      shape: BoxShape.circle,
                                      color: isSelected
                                          ? scheme.onPrimary
                                          : scheme.primary,
                                    ),
                                  ),
                                ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 18),
          Text(
            'رویدادهای ${PersianUtils.formatJalaliDate(selectedDateTime)}',
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: 10),
          if (dayEvents.isEmpty &&
              dayAssignments.isEmpty &&
              dayExams.isEmpty &&
              dayPhases.isEmpty)
            const Card(
              child: Padding(
                padding: EdgeInsets.all(16),
                child:
                    Text('در این تاریخ رویداد، آزمون یا مهلتی ثبت نشده است.'),
              ),
            ),
          ...dayExams.map(
            (ex) => Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Card(
                child: ListTile(
                  leading: Icon(Icons.quiz_outlined, color: scheme.error),
                  title: Text(ex.title),
                  subtitle:
                      Text('${ex.examType.persianLabel} · ${ex.classroom}'),
                ),
              ),
            ),
          ),
          ...dayAssignments.map(
            (a) => Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Card(
                child: ListTile(
                  leading: Icon(Icons.assignment_late_outlined,
                      color: scheme.primary),
                  title: Text(a.title),
                  subtitle: const Text('مهلت تحویل تمرین'),
                ),
              ),
            ),
          ),
          ...dayPhases.map(
            (entry) => Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Card(
                child: ListTile(
                  leading:
                      Icon(Icons.workspaces_outlined, color: scheme.secondary),
                  title: Text('${entry.project.title} · ${entry.phase.title}'),
                  subtitle: const Text('مهلت تحویل فاز پروژه'),
                ),
              ),
            ),
          ),
          ...dayEvents.map(
            (event) => Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Card(
                child: ListTile(
                  leading: Icon(Icons.event_rounded, color: scheme.primary),
                  title: Text(event.title),
                  subtitle: Text(
                      '${event.category.persianLabel} · ${event.location}'),
                  trailing: IconButton(
                    tooltip: 'یادآور',
                    onPressed: () => ref
                        .read(campusProvider.notifier)
                        .toggleEventReminder(event.id),
                    icon: Icon(
                      event.hasReminder
                          ? Icons.notifications_active_rounded
                          : Icons.notifications_off_outlined,
                      color: event.hasReminder ? scheme.primary : null,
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

  void _showAddEventSheet(BuildContext context, DateTime initialDate) {
    final titleCtrl = TextEditingController();
    final locationCtrl = TextEditingController();
    var category = EventCategory.personal;
    var date = initialDate;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setModalState) => SafeArea(
          child: SingleChildScrollView(
            padding: EdgeInsets.only(
              left: 20,
              right: 20,
              top: 20,
              bottom: MediaQuery.of(ctx).viewInsets.bottom + 24,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text('ثبت رویداد جدید',
                    style: Theme.of(context).textTheme.titleLarge),
                const SizedBox(height: 12),
                TextField(
                  controller: titleCtrl,
                  decoration: const InputDecoration(labelText: 'عنوان رویداد'),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: locationCtrl,
                  decoration:
                      const InputDecoration(labelText: 'مکان یا لینک جلسه'),
                ),
                const SizedBox(height: 10),
                OutlinedButton.icon(
                  onPressed: () async {
                    final picked = await showCampusDatePicker(
                      context: ctx,
                      initialDate: date,
                      firstDate:
                          DateTime.now().subtract(const Duration(days: 365)),
                      lastDate: DateTime.now().add(const Duration(days: 730)),
                    );
                    if (picked != null) {
                      setModalState(() => date = picked);
                    }
                  },
                  icon: const Icon(Icons.event_rounded, size: 18),
                  label: Text('تاریخ: ${PersianUtils.formatJalaliDate(date)}'),
                ),
                const SizedBox(height: 10),
                DropdownButtonFormField<EventCategory>(
                  initialValue: category,
                  decoration: const InputDecoration(labelText: 'دسته‌بندی'),
                  items: EventCategory.values
                      .map((c) => DropdownMenuItem(
                            value: c,
                            child: Text(c.persianLabel),
                          ))
                      .toList(),
                  onChanged: (v) {
                    if (v != null) setModalState(() => category = v);
                  },
                ),
                const SizedBox(height: 16),
                FilledButton(
                  onPressed: () {
                    if (titleCtrl.text.trim().isEmpty) return;
                    ref.read(campusProvider.notifier).addEvent(
                          title: titleCtrl.text.trim(),
                          category: category,
                          date: date,
                          location: locationCtrl.text.trim().isEmpty
                              ? 'دانشگاه'
                              : locationCtrl.text.trim(),
                        );
                    setState(() {
                      _selectedJalali = Jalali.fromDateTime(date);
                    });
                    Navigator.of(ctx).pop();
                  },
                  child: const Text('ثبت رویداد'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
