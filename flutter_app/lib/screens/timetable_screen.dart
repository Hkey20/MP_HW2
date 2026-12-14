import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../core/utils/persian_utils.dart';
import '../providers/campus_providers.dart';
import '../widgets/academic_cards.dart';
import 'course_details_screen.dart';

/// SCR_04_Timetable
class TimetableScreen extends ConsumerStatefulWidget {
  const TimetableScreen({super.key});

  @override
  ConsumerState<TimetableScreen> createState() => _TimetableScreenState();
}

class _TimetableScreenState extends ConsumerState<TimetableScreen> {
  late int _selectedDay;

  @override
  void initState() {
    super.initState();
    _selectedDay = PersianUtils.dayOfWeekPersian(DateTime.now());
  }

  @override
  Widget build(BuildContext context) {
    final semester = ref.watch(activeSemesterProvider);
    final timetable = ref.watch(weeklyTimetableProvider);
    final dayEntries = timetable[_selectedDay] ?? const [];
    final scheme = Theme.of(context).colorScheme;
    final now = DateTime.now();
    final currentTimeStr =
        '${now.hour.toString().padLeft(2, '0')}:${now.minute.toString().padLeft(2, '0')}';

    final activeCourses = ref.watch(coursesListProvider);

    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('برنامه هفتگی'),
            Text(
              semester.title,
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed:
            activeCourses.isEmpty ? null : () => _showAddSessionSheet(context),
        icon: const Icon(Icons.add_rounded),
        label: const Text('افزودن کلاس'),
      ),
      body: Column(
        children: [
          // Saturday .. Friday RTL Day Selector
          SizedBox(
            height: 64,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              itemCount: 7,
              separatorBuilder: (_, __) => const SizedBox(width: 8),
              itemBuilder: (context, index) {
                final dayNum = index + 1;
                final isSelected = _selectedDay == dayNum;
                final count = timetable[dayNum]?.length ?? 0;
                return ChoiceChip(
                  selected: isSelected,
                  onSelected: (_) => setState(() => _selectedDay = dayNum),
                  label: Text(
                    count > 0
                        ? '${PersianUtils.weekDays[index]} (${PersianUtils.toPersianDigits(count)})'
                        : PersianUtils.weekDays[index],
                  ),
                );
              },
            ),
          ),

          // Current Time Indicator Line
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
            child: Row(
              children: [
                Icon(Icons.access_time_rounded,
                    size: 16, color: scheme.primary),
                const SizedBox(width: 6),
                Text(
                  'زمان جاری ${PersianUtils.toPersianDigits(currentTimeStr)}',
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: scheme.primary,
                        fontWeight: FontWeight.w700,
                      ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Container(
                    height: 1.5,
                    color: scheme.primary.withValues(alpha: 0.35),
                  ),
                ),
              ],
            ),
          ),

          Expanded(
            child: dayEntries.isEmpty
                ? EmptyStateView(
                    icon: Icons.calendar_today_rounded,
                    title: 'برنامه هفتگی خالی',
                    subtitle:
                        'در روز ${PersianUtils.weekDays[_selectedDay - 1]} کلاسی ثبت نشده است.',
                    actionLabel:
                        activeCourses.isEmpty ? null : 'افزودن کلاس به این روز',
                    onAction: activeCourses.isEmpty
                        ? null
                        : () => _showAddSessionSheet(context),
                  )
                : ListView.separated(
                    padding: const EdgeInsets.fromLTRB(16, 16, 16, 88),
                    itemCount: dayEntries.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 12),
                    itemBuilder: (context, index) {
                      final entry = dayEntries[index];
                      return SessionCard(
                        course: entry.course,
                        session: entry.session,
                        hasConflict: entry.hasConflict,
                        onTap: () {
                          Navigator.of(context).push(
                            MaterialPageRoute(
                              builder: (_) => CourseDetailsScreen(
                                  courseId: entry.course.id),
                            ),
                          );
                        },
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }

  void _showAddSessionSheet(BuildContext context) {
    final courses = ref.read(coursesListProvider);
    if (courses.isEmpty) return;
    var selectedCourseId = courses.first.id;
    var dayOfWeek = _selectedDay;
    var startTime = const TimeOfDay(hour: 8, minute: 0);
    var endTime = const TimeOfDay(hour: 10, minute: 0);
    final roomCtrl = TextEditingController(
      text: courses.first.defaultRoom ?? '',
    );

    String formatTod(TimeOfDay t) =>
        '${t.hour.toString().padLeft(2, '0')}:${t.minute.toString().padLeft(2, '0')}';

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
                Text('افزودن جلسه به برنامه هفتگی',
                    style: Theme.of(context).textTheme.titleLarge),
                const SizedBox(height: 14),
                DropdownButtonFormField<int>(
                  initialValue: selectedCourseId,
                  decoration: const InputDecoration(labelText: 'انتخاب درس'),
                  items: courses
                      .map((c) => DropdownMenuItem(
                            value: c.id,
                            child: Text('${c.title} (${c.code})'),
                          ))
                      .toList(),
                  onChanged: (v) {
                    if (v != null) {
                      final course = courses.firstWhere((c) => c.id == v);
                      setModalState(() {
                        selectedCourseId = v;
                        if (roomCtrl.text.trim().isEmpty &&
                            course.defaultRoom != null) {
                          roomCtrl.text = course.defaultRoom!;
                        }
                      });
                    }
                  },
                ),
                const SizedBox(height: 10),
                DropdownButtonFormField<int>(
                  initialValue: dayOfWeek,
                  decoration: const InputDecoration(labelText: 'روز هفته'),
                  items: List.generate(
                    7,
                    (i) => DropdownMenuItem(
                      value: i + 1,
                      child: Text(PersianUtils.weekDays[i]),
                    ),
                  ),
                  onChanged: (v) {
                    if (v != null) setModalState(() => dayOfWeek = v);
                  },
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: () async {
                          final picked = await showTimePicker(
                            context: ctx,
                            initialTime: startTime,
                          );
                          if (picked != null) {
                            setModalState(() => startTime = picked);
                          }
                        },
                        icon: const Icon(Icons.schedule_rounded, size: 18),
                        label: Text(
                            'شروع: ${PersianUtils.toPersianDigits(formatTod(startTime))}'),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: () async {
                          final picked = await showTimePicker(
                            context: ctx,
                            initialTime: endTime,
                          );
                          if (picked != null) {
                            setModalState(() => endTime = picked);
                          }
                        },
                        icon: const Icon(Icons.schedule_rounded, size: 18),
                        label: Text(
                            'پایان: ${PersianUtils.toPersianDigits(formatTod(endTime))}'),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: roomCtrl,
                  decoration:
                      const InputDecoration(labelText: 'محل برگزاری (کلاس)'),
                ),
                const SizedBox(height: 16),
                FilledButton(
                  onPressed: () {
                    ref.read(campusProvider.notifier).addSession(
                          courseId: selectedCourseId,
                          dayOfWeek: dayOfWeek,
                          startTime: formatTod(startTime),
                          endTime: formatTod(endTime),
                          classroom: roomCtrl.text.trim(),
                        );
                    setState(() => _selectedDay = dayOfWeek);
                    Navigator.of(ctx).pop();
                  },
                  child: const Text('ثبت در برنامه هفتگی'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
