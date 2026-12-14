import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../core/utils/persian_utils.dart';
import '../providers/campus_providers.dart';
import '../widgets/academic_cards.dart';
import 'course_details_screen.dart';

/// SCR_02_CoursesList
class CoursesListScreen extends ConsumerStatefulWidget {
  const CoursesListScreen({super.key});

  @override
  ConsumerState<CoursesListScreen> createState() => _CoursesListScreenState();
}

class _CoursesListScreenState extends ConsumerState<CoursesListScreen> {
  String _query = '';
  String _filter = 'all'; // 'all' | 'hasProject' | 'satMon'

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(campusProvider);
    final activeCourses = state.activeCourses;
    final totalUnits = activeCourses.fold<int>(0, (s, c) => s + c.credits);

    final filtered = activeCourses.where((course) {
      if (_query.isNotEmpty) {
        final q = _query.trim();
        final matches = course.title.contains(q) ||
            course.code.toLowerCase().contains(q.toLowerCase()) ||
            course.instructor.contains(q);
        if (!matches) return false;
      }
      if (_filter == 'hasProject') {
        return state.projects.any((p) => p.courseId == course.id);
      }
      if (_filter == 'satMon') {
        return state.sessions.any((s) =>
            s.courseId == course.id && (s.dayOfWeek == 1 || s.dayOfWeek == 3));
      }
      return true;
    }).toList();

    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('دروس تحصیلی'),
            Text(
              '${PersianUtils.toPersianDigits(activeCourses.length)} درس · ${PersianUtils.toPersianDigits(totalUnits)} واحد',
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showAddCourseDialog(context),
        icon: const Icon(Icons.add_rounded),
        label: const Text('افزودن درس جدید'),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
            child: TextField(
              onChanged: (v) => setState(() => _query = v),
              decoration: const InputDecoration(
                prefixIcon: Icon(Icons.search_rounded),
                hintText: 'جستجوی درس، کد یا استاد...',
              ),
            ),
          ),
          SizedBox(
            height: 48,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              children: [
                ChoiceChip(
                  label: const Text('همه'),
                  selected: _filter == 'all',
                  onSelected: (_) => setState(() => _filter = 'all'),
                ),
                const SizedBox(width: 8),
                ChoiceChip(
                  label: const Text('دارای پروژه'),
                  selected: _filter == 'hasProject',
                  onSelected: (_) => setState(() => _filter = 'hasProject'),
                ),
                const SizedBox(width: 8),
                ChoiceChip(
                  label: const Text('شنبه/دوشنبه'),
                  selected: _filter == 'satMon',
                  onSelected: (_) => setState(() => _filter = 'satMon'),
                ),
              ],
            ),
          ),
          Expanded(
            child: filtered.isEmpty
                ? EmptyStateView(
                    icon: Icons.school_outlined,
                    title: 'فهرست دروس خالی',
                    subtitle:
                        'هنوز درسی با این مشخصات برای این نیم‌سال ثبت نشده است.',
                    actionLabel: 'افزودن درس جدید',
                    onAction: () => _showAddCourseDialog(context),
                  )
                : ListView.separated(
                    padding: const EdgeInsets.fromLTRB(16, 12, 16, 88),
                    itemCount: filtered.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 12),
                    itemBuilder: (context, index) {
                      final course = filtered[index];
                      final activeAssignments = state.assignments
                          .where(
                              (a) => a.courseId == course.id && !a.isCompleted)
                          .length;
                      final projectCount = state.projects
                          .where((p) => p.courseId == course.id)
                          .length;
                      final courseSessions = state.sessions
                          .where((s) => s.courseId == course.id)
                          .toList();
                      final scheduleLabel = courseSessions.isEmpty
                          ? (course.defaultRoom ?? 'بدون زمان‌بندی')
                          : '${courseSessions.map((s) => PersianUtils.weekDays[s.dayOfWeek - 1]).toSet().join(' و ')} ${PersianUtils.toPersianDigits(courseSessions.first.startTime)}';

                      return Card(
                        child: InkWell(
                          onTap: () {
                            Navigator.of(context).push(
                              MaterialPageRoute(
                                builder: (_) =>
                                    CourseDetailsScreen(courseId: course.id),
                              ),
                            );
                          },
                          borderRadius: BorderRadius.circular(16),
                          child: Padding(
                            padding: const EdgeInsets.all(16),
                            child: Row(
                              children: [
                                Container(
                                  width: 48,
                                  height: 48,
                                  decoration: BoxDecoration(
                                    color: course.color.withValues(alpha: 0.15),
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: Center(
                                    child: Text(
                                      course.code,
                                      style: Theme.of(context)
                                          .textTheme
                                          .bodySmall
                                          ?.copyWith(
                                            color: course.color,
                                            fontWeight: FontWeight.w700,
                                          ),
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 14),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Row(
                                        children: [
                                          Expanded(
                                            child: Text(
                                              course.title,
                                              style: Theme.of(context)
                                                  .textTheme
                                                  .titleMedium,
                                            ),
                                          ),
                                          Text(
                                            '${PersianUtils.toPersianDigits(course.credits)} واحد',
                                            style: Theme.of(context)
                                                .textTheme
                                                .bodySmall
                                                ?.copyWith(
                                                  color: course.color,
                                                  fontWeight: FontWeight.w700,
                                                ),
                                          ),
                                        ],
                                      ),
                                      const SizedBox(height: 4),
                                      Text(
                                        '${course.instructor} · $scheduleLabel',
                                        style: Theme.of(context)
                                            .textTheme
                                            .bodyMedium,
                                      ),
                                      const SizedBox(height: 4),
                                      Text(
                                        '${PersianUtils.toPersianDigits(activeAssignments)} تمرین فعال · ${PersianUtils.toPersianDigits(projectCount)} پروژه',
                                        style: Theme.of(context)
                                            .textTheme
                                            .bodySmall,
                                      ),
                                    ],
                                  ),
                                ),
                                const Icon(Icons.chevron_right_rounded),
                              ],
                            ),
                          ),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }

  void _showAddCourseDialog(BuildContext context) {
    final titleCtrl = TextEditingController();
    final codeCtrl = TextEditingController();
    final instructorCtrl = TextEditingController();
    final roomCtrl = TextEditingController();
    var credits = 3;
    var selectedColor = '#2563EB';
    final selectedDays = <int>{1, 3}; // پیش‌فرض: شنبه و دوشنبه
    var startTime = const TimeOfDay(hour: 8, minute: 0);
    var endTime = const TimeOfDay(hour: 10, minute: 0);
    final stagedSessions = <({
      int dayOfWeek,
      String startTime,
      String endTime,
      String classroom,
    })>[];

    String formatTod(TimeOfDay t) =>
        '${t.hour.toString().padLeft(2, '0')}:${t.minute.toString().padLeft(2, '0')}';

    const palette = [
      '#2563EB',
      '#0D9488',
      '#7C3AED',
      '#D97706',
      '#E11D48',
    ];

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
                Text('افزودن درس جدید',
                    style: Theme.of(context).textTheme.titleLarge),
                const SizedBox(height: 14),
                TextField(
                  controller: titleCtrl,
                  decoration: const InputDecoration(
                      labelText: 'نام درس (مثال: هوش مصنوعی)'),
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      flex: 2,
                      child: TextField(
                        controller: codeCtrl,
                        decoration: const InputDecoration(
                            labelText: 'کد درس (مثال: CE405)'),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: DropdownButtonFormField<int>(
                        initialValue: credits,
                        decoration: const InputDecoration(labelText: 'واحد'),
                        items: [1, 2, 3, 4]
                            .map((u) => DropdownMenuItem(
                                  value: u,
                                  child: Text(PersianUtils.toPersianDigits(u)),
                                ))
                            .toList(),
                        onChanged: (v) {
                          if (v != null) setModalState(() => credits = v);
                        },
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: instructorCtrl,
                  decoration: const InputDecoration(labelText: 'نام استاد'),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: roomCtrl,
                  decoration: const InputDecoration(
                      labelText: 'کلاس پیش‌فرض (اختیاری)'),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Text('رنگ درس:',
                        style: Theme.of(context).textTheme.bodyMedium),
                    const SizedBox(width: 10),
                    for (final hex in palette)
                      GestureDetector(
                        onTap: () => setModalState(() => selectedColor = hex),
                        child: Container(
                          width: 28,
                          height: 28,
                          margin: const EdgeInsetsDirectional.only(end: 8),
                          decoration: BoxDecoration(
                            color: Color(
                              int.parse('FF${hex.replaceFirst('#', '')}',
                                  radix: 16),
                            ),
                            shape: BoxShape.circle,
                            border: selectedColor == hex
                                ? Border.all(
                                    color:
                                        Theme.of(context).colorScheme.onSurface,
                                    width: 2.5,
                                  )
                                : null,
                          ),
                        ),
                      ),
                  ],
                ),
                const Divider(height: 24),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('برنامه هفتگی کلاس‌ها',
                        style: Theme.of(context).textTheme.titleMedium),
                    TextButton.icon(
                      onPressed: selectedDays.isEmpty
                          ? null
                          : () {
                              setModalState(() {
                                final sortedDays = selectedDays.toList()
                                  ..sort();
                                for (final d in sortedDays) {
                                  stagedSessions.add((
                                    dayOfWeek: d,
                                    startTime: formatTod(startTime),
                                    endTime: formatTod(endTime),
                                    classroom: roomCtrl.text.trim(),
                                  ));
                                }
                                selectedDays.clear();
                              });
                            },
                      icon: const Icon(Icons.add_rounded, size: 18),
                      label: const Text('افزودن به لیست'),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: List.generate(7, (idx) {
                    final dayNum = idx + 1;
                    final active = selectedDays.contains(dayNum);
                    return FilterChip(
                      label: Text(PersianUtils.weekDays[idx]),
                      selected: active,
                      onSelected: (v) {
                        setModalState(() {
                          if (v) {
                            selectedDays.add(dayNum);
                          } else {
                            selectedDays.remove(dayNum);
                          }
                        });
                      },
                    );
                  }),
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
                if (stagedSessions.isNotEmpty) ...[
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 6,
                    runSpacing: 6,
                    children: stagedSessions.asMap().entries.map((entry) {
                      final idx = entry.key;
                      final s = entry.value;
                      return Chip(
                        label: Text(
                          '${PersianUtils.weekDays[s.dayOfWeek - 1]} ${PersianUtils.toPersianDigits(s.startTime)}-${PersianUtils.toPersianDigits(s.endTime)}',
                        ),
                        onDeleted: () =>
                            setModalState(() => stagedSessions.removeAt(idx)),
                      );
                    }).toList(),
                  ),
                ],
                const SizedBox(height: 16),
                FilledButton(
                  onPressed: () {
                    if (titleCtrl.text.trim().isEmpty) return;
                    final sessionsToCreate = [...stagedSessions];
                    if (selectedDays.isNotEmpty) {
                      final sortedDays = selectedDays.toList()..sort();
                      for (final d in sortedDays) {
                        sessionsToCreate.add((
                          dayOfWeek: d,
                          startTime: formatTod(startTime),
                          endTime: formatTod(endTime),
                          classroom: roomCtrl.text.trim(),
                        ));
                      }
                    }
                    ref.read(campusProvider.notifier).addCourse(
                          title: titleCtrl.text.trim(),
                          code: codeCtrl.text.trim().isEmpty
                              ? 'CE100'
                              : codeCtrl.text.trim(),
                          instructor: instructorCtrl.text.trim().isEmpty
                              ? 'استاد مدعو'
                              : instructorCtrl.text.trim(),
                          credits: credits,
                          colorHex: selectedColor,
                          defaultRoom: roomCtrl.text.trim().isEmpty
                              ? null
                              : roomCtrl.text.trim(),
                          initialSessions: sessionsToCreate,
                        );
                    Navigator.of(ctx).pop();
                  },
                  child: const Text('ثبت درس و برنامه کلاس‌ها'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
