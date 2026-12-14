import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../core/theme/app_colors.dart';
import '../core/utils/persian_utils.dart';
import '../data/models/campus_models.dart';
import '../providers/campus_providers.dart';
import '../widgets/academic_cards.dart';
import '../widgets/extend_deadline_sheet.dart';

/// SCR_03_CourseDetails
class CourseDetailsScreen extends ConsumerWidget {
  const CourseDetailsScreen({
    super.key,
    required this.courseId,
    this.initialTab = 0,
  });

  final int courseId;
  final int initialTab;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(campusProvider);
    final course = state.courses.firstWhere(
      (c) => c.id == courseId,
      orElse: () => state.courses.first,
    );
    final sessions =
        state.sessions.where((s) => s.courseId == course.id).toList();
    final assignments =
        state.assignments.where((a) => a.courseId == course.id).toList();
    final projects =
        state.projects.where((p) => p.courseId == course.id).toList();
    final exams = state.exams.where((e) => e.courseId == course.id).toList();

    return DefaultTabController(
      length: 4,
      initialIndex: initialTab,
      child: Scaffold(
        appBar: AppBar(
          title: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(course.title),
              Text(
                'کد درس ${course.code} · ${course.instructor}',
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ],
          ),
          bottom: const TabBar(
            tabs: [
              Tab(text: 'نمای کلی'),
              Tab(text: 'تمرین‌ها'),
              Tab(text: 'پروژه‌ها'),
              Tab(text: 'آزمون‌ها'),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            // Tab 1: Overview
            ListView(
              padding: const EdgeInsets.all(16),
              children: [
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('اطلاعات درس',
                            style: Theme.of(context).textTheme.titleMedium),
                        const SizedBox(height: 10),
                        Text('استاد: ${course.instructor}'),
                        Text(
                            'تعداد واحد: ${PersianUtils.toPersianDigits(course.credits)} واحد'),
                        if (course.defaultRoom != null)
                          Text('کلاس پیش‌فرض: ${course.defaultRoom}'),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('جلسات هفتگی',
                        style: Theme.of(context).textTheme.titleLarge),
                    TextButton.icon(
                      onPressed: () =>
                          _showAddCourseSessionSheet(context, ref, course),
                      icon: const Icon(Icons.add_rounded, size: 18),
                      label: const Text('افزودن جلسه'),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                if (sessions.isEmpty)
                  const Text('جلسه‌ای ثبت نشده است.')
                else
                  ...sessions.map((s) => Padding(
                        padding: const EdgeInsets.only(bottom: 10),
                        child: SessionCard(course: course, session: s),
                      )),
              ],
            ),

            // Tab 2: Assignments + Checklist + Extend Deadline
            assignments.isEmpty
                ? const EmptyStateView(
                    icon: Icons.assignment_outlined,
                    title: 'تمرینی ثبت نشده است',
                    subtitle: 'برای این درس تمرینی تعریف نشده است.',
                  )
                : ListView.separated(
                    padding: const EdgeInsets.all(16),
                    itemCount: assignments.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 12),
                    itemBuilder: (context, index) {
                      final assignment = assignments[index];
                      return _InteractiveAssignmentDetailCard(
                        assignment: assignment,
                      );
                    },
                  ),

            // Tab 3: Multi-phase Projects
            projects.isEmpty
                ? const EmptyStateView(
                    icon: Icons.workspaces_outlined,
                    title: 'پروژه‌ای تعریف نشده است',
                    subtitle:
                        'پروژه‌های فازی این درس اینجا نمایش داده می‌شوند.',
                  )
                : ListView.separated(
                    padding: const EdgeInsets.all(16),
                    itemCount: projects.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 12),
                    itemBuilder: (context, index) {
                      final project = projects[index];
                      return _ProjectDetailCard(project: project);
                    },
                  ),

            // Tab 4: Exams & Quizzes + Prep Slider
            exams.isEmpty
                ? const EmptyStateView(
                    icon: Icons.quiz_outlined,
                    title: 'آزمونی ثبت نشده است',
                    subtitle: 'زمان‌بندی میان‌ترم، پایان‌ترم و کوییزها.',
                  )
                : ListView.separated(
                    padding: const EdgeInsets.all(16),
                    itemCount: exams.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 12),
                    itemBuilder: (context, index) {
                      final exam = exams[index];
                      return Card(
                        child: Padding(
                          padding: const EdgeInsets.all(16),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(exam.title,
                                      style: Theme.of(context)
                                          .textTheme
                                          .titleMedium),
                                  Text(exam.examType.persianLabel,
                                      style: Theme.of(context)
                                          .textTheme
                                          .bodySmall),
                                ],
                              ),
                              const SizedBox(height: 6),
                              Text(
                                '${PersianUtils.formatJalaliDate(exam.examDate)} · ${exam.classroom}${exam.seatNumber != null ? ' · صندلی ${PersianUtils.toPersianDigits(exam.seatNumber!)}' : ''}',
                                style: Theme.of(context).textTheme.bodyMedium,
                              ),
                              if (exam.topics != null) ...[
                                const SizedBox(height: 6),
                                Text('مباحث: ${exam.topics}',
                                    style:
                                        Theme.of(context).textTheme.bodySmall),
                              ],
                              const SizedBox(height: 12),
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  const Text('میزان آمادگی مطالعه'),
                                  Text(
                                    '٪${PersianUtils.toPersianDigits(exam.prepPercent)}',
                                    style:
                                        Theme.of(context).textTheme.titleMedium,
                                  ),
                                ],
                              ),
                              Slider(
                                value: exam.prepPercent.toDouble(),
                                min: 0,
                                max: 100,
                                divisions: 20,
                                onChanged: (val) {
                                  ref
                                      .read(campusProvider.notifier)
                                      .updateExamPrep(exam.id, val.round());
                                },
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
    );
  }

  void _showAddCourseSessionSheet(
    BuildContext context,
    WidgetRef ref,
    Course course,
  ) {
    var dayOfWeek = 1;
    var startTime = const TimeOfDay(hour: 8, minute: 0);
    var endTime = const TimeOfDay(hour: 10, minute: 0);
    final roomCtrl = TextEditingController(text: course.defaultRoom ?? '');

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
                Text('افزودن جلسه به ${course.title}',
                    style: Theme.of(context).textTheme.titleLarge),
                const SizedBox(height: 14),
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
                  decoration: const InputDecoration(labelText: 'کلاس برگزاری'),
                ),
                const SizedBox(height: 16),
                FilledButton(
                  onPressed: () {
                    ref.read(campusProvider.notifier).addSession(
                          courseId: course.id,
                          dayOfWeek: dayOfWeek,
                          startTime: formatTod(startTime),
                          endTime: formatTod(endTime),
                          classroom: roomCtrl.text.trim(),
                        );
                    Navigator.of(ctx).pop();
                  },
                  child: const Text('ثبت جلسه'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _InteractiveAssignmentDetailCard extends ConsumerWidget {
  const _InteractiveAssignmentDetailCard({required this.assignment});

  final Assignment assignment;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final status = assignment.statusAt(DateTime.now());
    final scheme = Theme.of(context).colorScheme;
    final extColor = isDark ? AppColors.extendedDark : AppColors.extendedLight;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(assignment.title,
                      style: Theme.of(context).textTheme.titleMedium),
                ),
                Text(
                  status.persianLabel,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: status == AssignmentStatus.extended
                            ? extColor
                            : scheme.primary,
                        fontWeight: FontWeight.w700,
                      ),
                ),
              ],
            ),
            const SizedBox(height: 6),
            Text(
              assignment.extendedDeadline != null
                  ? 'تمدید تا ${PersianUtils.formatShortJalali(assignment.extendedDeadline!)} · مهلت رسمی: ${PersianUtils.formatShortJalali(assignment.originalDeadline)}'
                  : 'مهلت تحویل: ${PersianUtils.formatShortJalali(assignment.originalDeadline)}',
              style: Theme.of(context).textTheme.bodySmall,
            ),
            const SizedBox(height: 12),
            Text(
              'چک‌لیست سوالات (${PersianUtils.toPersianDigits(assignment.completedChecklistCount)} از ${PersianUtils.toPersianDigits(assignment.checklist.length)}):',
              style: Theme.of(context).textTheme.labelLarge,
            ),
            const SizedBox(height: 6),
            ...assignment.checklist.map(
              (item) => CheckboxListTile(
                value: item.isDone,
                contentPadding: EdgeInsets.zero,
                controlAffinity: ListTileControlAffinity.leading,
                title: Text(
                  item.title,
                  style: TextStyle(
                    decoration: item.isDone ? TextDecoration.lineThrough : null,
                  ),
                ),
                onChanged: (_) {
                  ref
                      .read(campusProvider.notifier)
                      .toggleChecklistItem(assignment.id, item.id);
                },
              ),
            ),
            const SizedBox(height: 6),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                OutlinedButton.icon(
                  onPressed: () {
                    showModalBottomSheet(
                      context: context,
                      isScrollControlled: true,
                      builder: (_) => ExtendDeadlineSheet(
                        assignment: assignment,
                        onConfirm: (newDate, reason) {
                          ref
                              .read(campusProvider.notifier)
                              .extendAssignmentDeadline(
                                assignmentId: assignment.id,
                                newDeadline: newDate,
                                reason: reason,
                              );
                        },
                      ),
                    );
                  },
                  icon: const Icon(Icons.schedule_rounded, size: 18),
                  label: const Text('تمدید مهلت'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _ProjectDetailCard extends ConsumerWidget {
  const _ProjectDetailCard({required this.project});

  final CourseProject project;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final scheme = Theme.of(context).colorScheme;
    final pct = (project.overallProgress * 100).round();

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(project.title,
                      style: Theme.of(context).textTheme.titleMedium),
                ),
                Text(
                  '٪${PersianUtils.toPersianDigits(pct)}',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        color: scheme.primary,
                      ),
                ),
              ],
            ),
            if (project.description != null) ...[
              const SizedBox(height: 4),
              Text(project.description!,
                  style: Theme.of(context).textTheme.bodyMedium),
            ],
            const SizedBox(height: 10),
            ClipRRect(
              borderRadius: BorderRadius.circular(6),
              child: LinearProgressIndicator(
                value: project.overallProgress,
                minHeight: 7,
              ),
            ),
            const SizedBox(height: 14),
            ...project.phases.map(
              (phase) => Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '${phase.title} · تحویل ${PersianUtils.formatShortJalali(phase.deadline)}',
                    style: Theme.of(context).textTheme.labelLarge,
                  ),
                  ...phase.tasks.map(
                    (task) => CheckboxListTile(
                      value: task.isCompleted,
                      contentPadding: EdgeInsets.zero,
                      controlAffinity: ListTileControlAffinity.leading,
                      title: Text(task.title),
                      onChanged: (_) {
                        ref
                            .read(campusProvider.notifier)
                            .toggleProjectTask(project.id, phase.id, task.id);
                      },
                    ),
                  ),
                  const Divider(height: 16),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
