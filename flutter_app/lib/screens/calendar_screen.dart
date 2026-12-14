import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shamsi_date/shamsi_date.dart';
import '../core/utils/persian_utils.dart';
import '../data/models/campus_models.dart';
import '../providers/campus_providers.dart';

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

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(campusProvider);
    final scheme = Theme.of(context).colorScheme;
    final selectedDateTime = _selectedJalali.toDateTime();
    final monthLength = _selectedJalali.monthLength;

    final dayEvents = state.events.where((e) {
      final j = Jalali.fromDateTime(e.eventDate);
      return j.year == _selectedJalali.year &&
          j.month == _selectedJalali.month &&
          j.day == _selectedJalali.day;
    }).toList();

    final dayAssignments = state.assignments.where((a) {
      final j = Jalali.fromDateTime(a.effectiveDeadline);
      return j.year == _selectedJalali.year &&
          j.month == _selectedJalali.month &&
          j.day == _selectedJalali.day;
    }).toList();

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
                    itemCount: monthLength,
                    itemBuilder: (context, idx) {
                      final day = idx + 1;
                      final isSelected = _selectedJalali.day == day;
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
                          ),
                          child: Center(
                            child: Text(
                              PersianUtils.toPersianDigits(day),
                              style: TextStyle(
                                color: isSelected
                                    ? scheme.onPrimary
                                    : scheme.onSurface,
                                fontWeight: isSelected
                                    ? FontWeight.w700
                                    : FontWeight.w400,
                              ),
                            ),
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
          if (dayEvents.isEmpty && dayAssignments.isEmpty)
            const Card(
              child: Padding(
                padding: EdgeInsets.all(16),
                child: Text('در این تاریخ رویداد یا مهلتی ثبت نشده است.'),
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

  void _showAddEventSheet(BuildContext context, DateTime date) {
    final titleCtrl = TextEditingController();
    final locationCtrl = TextEditingController();
    var category = EventCategory.personal;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setModalState) => Padding(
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
                  Navigator.of(ctx).pop();
                },
                child: const Text('ثبت رویداد'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
