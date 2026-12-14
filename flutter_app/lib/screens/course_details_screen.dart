import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../core/theme/app_colors.dart';
import '../core/utils/persian_utils.dart';
import '../data/models/campus_models.dart';
import '../providers/campus_providers.dart';
import '../widgets/academic_cards.dart';
import '../widgets/extend_deadline_sheet.dart';
import '../widgets/jalali_date_picker.dart';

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
      child: Builder(
        builder: (tabContext) => Scaffold(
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
          floatingActionButton: FloatingActionButton.extended(
            onPressed: () {
              final tabIdx = DefaultTabController.of(tabContext).index;
              switch (tabIdx) {
                case 0:
                  _showAddCourseSessionSheet(context, ref, course);
                case 1:
                  _showAddAssignmentSheet(context, ref, course);
                case 2:
                  _showAddProjectSheet(context, ref, course);
                case 3:
                  _showAddExamSheet(context, ref, course);
              }
            },
            icon: const Icon(Icons.add_rounded),
            label: const Text('افزودن به درس'),
          ),
          body: TabBarView(
            children: [
              // Tab 1: Overview
              ListView(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 88),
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
                  const SizedBox(height: 16),
                  OutlinedButton.icon(
                    onPressed: () =>
                        _showAddCourseEventSheet(context, ref, course),
                    icon: const Icon(Icons.event_available_rounded, size: 18),
                    label: const Text('ثبت رویداد مرتبط با این درس در تقویم'),
                  ),
                ],
              ),

              // Tab 2: Assignments + Checklist + Extend Deadline
              assignments.isEmpty
                  ? EmptyStateView(
                      icon: Icons.assignment_outlined,
                      title: 'تمرینی ثبت نشده است',
                      subtitle: 'برای این درس تمرینی تعریف نشده است.',
                      actionLabel: 'افزودن تمرین',
                      onAction: () =>
                          _showAddAssignmentSheet(context, ref, course),
                    )
                  : ListView.separated(
                      padding: const EdgeInsets.fromLTRB(16, 16, 16, 88),
                      itemCount: assignments.length + 1,
                      separatorBuilder: (_, __) => const SizedBox(height: 12),
                      itemBuilder: (context, index) {
                        if (index == 0) {
                          return Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text('تمرین‌های درس',
                                  style:
                                      Theme.of(context).textTheme.titleLarge),
                              TextButton.icon(
                                onPressed: () => _showAddAssignmentSheet(
                                    context, ref, course),
                                icon: const Icon(Icons.add_rounded, size: 18),
                                label: const Text('تمرین جدید'),
                              ),
                            ],
                          );
                        }
                        final assignment = assignments[index - 1];
                        return _InteractiveAssignmentDetailCard(
                          assignment: assignment,
                        );
                      },
                    ),

              // Tab 3: Multi-phase Projects
              projects.isEmpty
                  ? EmptyStateView(
                      icon: Icons.workspaces_outlined,
                      title: 'پروژه‌ای تعریف نشده است',
                      subtitle:
                          'پروژه‌های فازی این درس اینجا نمایش داده می‌شوند.',
                      actionLabel: 'افزودن پروژه',
                      onAction: () =>
                          _showAddProjectSheet(context, ref, course),
                    )
                  : ListView.separated(
                      padding: const EdgeInsets.fromLTRB(16, 16, 16, 88),
                      itemCount: projects.length + 1,
                      separatorBuilder: (_, __) => const SizedBox(height: 12),
                      itemBuilder: (context, index) {
                        if (index == 0) {
                          return Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text('پروژه‌های درس',
                                  style:
                                      Theme.of(context).textTheme.titleLarge),
                              TextButton.icon(
                                onPressed: () =>
                                    _showAddProjectSheet(context, ref, course),
                                icon: const Icon(Icons.add_rounded, size: 18),
                                label: const Text('پروژه جدید'),
                              ),
                            ],
                          );
                        }
                        final project = projects[index - 1];
                        return _ProjectDetailCard(
                          project: project,
                          onAddPhase: () =>
                              _showAddPhaseSheet(context, ref, project),
                        );
                      },
                    ),

              // Tab 4: Exams & Quizzes + Prep Slider
              exams.isEmpty
                  ? EmptyStateView(
                      icon: Icons.quiz_outlined,
                      title: 'آزمونی ثبت نشده است',
                      subtitle: 'زمان‌بندی میان‌ترم، پایان‌ترم و کوییزها.',
                      actionLabel: 'افزودن آزمون / کوییز',
                      onAction: () => _showAddExamSheet(context, ref, course),
                    )
                  : ListView.separated(
                      padding: const EdgeInsets.fromLTRB(16, 16, 16, 88),
                      itemCount: exams.length + 1,
                      separatorBuilder: (_, __) => const SizedBox(height: 12),
                      itemBuilder: (context, index) {
                        if (index == 0) {
                          return Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text('آزمون‌ها و کوییزها',
                                  style:
                                      Theme.of(context).textTheme.titleLarge),
                              TextButton.icon(
                                onPressed: () =>
                                    _showAddExamSheet(context, ref, course),
                                icon: const Icon(Icons.add_rounded, size: 18),
                                label: const Text('آزمون جدید'),
                              ),
                            ],
                          );
                        }
                        final exam = exams[index - 1];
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
                                    Expanded(
                                      child: Text(exam.title,
                                          style: Theme.of(context)
                                              .textTheme
                                              .titleMedium),
                                    ),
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
                                      style: Theme.of(context)
                                          .textTheme
                                          .bodySmall),
                                ],
                                const SizedBox(height: 12),
                                Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    const Text('میزان آمادگی مطالعه'),
                                    Text(
                                      '٪${PersianUtils.toPersianDigits(exam.prepPercent)}',
                                      style: Theme.of(context)
                                          .textTheme
                                          .titleMedium,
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

  void _showAddAssignmentSheet(
    BuildContext context,
    WidgetRef ref,
    Course course,
  ) {
    final titleCtrl = TextEditingController();
    final descCtrl = TextEditingController();
    final checklistCtrl = TextEditingController();
    var deadline = DateTime.now().add(const Duration(days: 7));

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
                Text('افزودن تمرین جدید (${course.title})',
                    style: Theme.of(context).textTheme.titleLarge),
                const SizedBox(height: 14),
                TextField(
                  controller: titleCtrl,
                  decoration: const InputDecoration(
                    labelText: 'عنوان تمرین (مثال: سری چهارم تمرین)',
                  ),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: descCtrl,
                  decoration:
                      const InputDecoration(labelText: 'توضیحات (اختیاری)'),
                ),
                const SizedBox(height: 10),
                OutlinedButton.icon(
                  onPressed: () async {
                    final picked = await showCampusDatePicker(
                      context: ctx,
                      initialDate: deadline,
                      firstDate:
                          DateTime.now().subtract(const Duration(days: 30)),
                      lastDate: DateTime.now().add(const Duration(days: 365)),
                    );
                    if (picked != null) {
                      setModalState(() => deadline = picked);
                    }
                  },
                  icon: const Icon(Icons.event_rounded, size: 18),
                  label: Text(
                      'مهلت تحویل: ${PersianUtils.formatJalaliDate(deadline)}'),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: checklistCtrl,
                  maxLines: 3,
                  decoration: const InputDecoration(
                    labelText: 'سوالات یا موارد چک‌لیست (هر مورد در یک خط)',
                    hintText: 'سوال ۱\nسوال ۲',
                  ),
                ),
                const SizedBox(height: 16),
                FilledButton(
                  onPressed: () {
                    if (titleCtrl.text.trim().isEmpty) return;
                    ref.read(campusProvider.notifier).addAssignment(
                          courseId: course.id,
                          title: titleCtrl.text.trim(),
                          description: descCtrl.text.trim(),
                          deadline: deadline,
                          checklistTitles: checklistCtrl.text.split('\n'),
                        );
                    Navigator.of(ctx).pop();
                  },
                  child: const Text('ثبت تمرین'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _showAddProjectSheet(
    BuildContext context,
    WidgetRef ref,
    Course course,
  ) {
    final titleCtrl = TextEditingController();
    final descCtrl = TextEditingController();
    final phaseTitleCtrl =
        TextEditingController(text: 'فاز ۱: پیاده‌سازی اولیه');
    final tasksCtrl = TextEditingController();
    var phaseDeadline = DateTime.now().add(const Duration(days: 14));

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
                Text('افزودن پروژه جدید (${course.title})',
                    style: Theme.of(context).textTheme.titleLarge),
                const SizedBox(height: 14),
                TextField(
                  controller: titleCtrl,
                  decoration: const InputDecoration(labelText: 'عنوان پروژه'),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: descCtrl,
                  decoration:
                      const InputDecoration(labelText: 'توضیحات (اختیاری)'),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: phaseTitleCtrl,
                  decoration: const InputDecoration(labelText: 'عنوان فاز اول'),
                ),
                const SizedBox(height: 10),
                OutlinedButton.icon(
                  onPressed: () async {
                    final picked = await showCampusDatePicker(
                      context: ctx,
                      initialDate: phaseDeadline,
                      firstDate:
                          DateTime.now().subtract(const Duration(days: 30)),
                      lastDate: DateTime.now().add(const Duration(days: 365)),
                    );
                    if (picked != null) {
                      setModalState(() => phaseDeadline = picked);
                    }
                  },
                  icon: const Icon(Icons.event_rounded, size: 18),
                  label: Text(
                      'تحویل فاز اول: ${PersianUtils.formatJalaliDate(phaseDeadline)}'),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: tasksCtrl,
                  maxLines: 3,
                  decoration: const InputDecoration(
                    labelText: 'تسک‌های فاز اول (هر تسک در یک خط)',
                    hintText: 'طراحی معماری\nپیاده‌سازی ماژول اصلی',
                  ),
                ),
                const SizedBox(height: 16),
                FilledButton(
                  onPressed: () {
                    if (titleCtrl.text.trim().isEmpty) return;
                    ref.read(campusProvider.notifier).addProject(
                          courseId: course.id,
                          title: titleCtrl.text.trim(),
                          description: descCtrl.text.trim(),
                          initialPhaseTitle: phaseTitleCtrl.text.trim(),
                          initialPhaseDeadline: phaseDeadline,
                          taskTitles: tasksCtrl.text.split('\n'),
                        );
                    Navigator.of(ctx).pop();
                  },
                  child: const Text('ثبت پروژه'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _showAddPhaseSheet(
    BuildContext context,
    WidgetRef ref,
    CourseProject project,
  ) {
    final titleCtrl = TextEditingController(
      text: 'فاز ${PersianUtils.toPersianDigits(project.phases.length + 1)}: ',
    );
    final tasksCtrl = TextEditingController();
    var deadline = DateTime.now().add(const Duration(days: 14));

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
                Text('افزودن فاز به ${project.title}',
                    style: Theme.of(context).textTheme.titleLarge),
                const SizedBox(height: 14),
                TextField(
                  controller: titleCtrl,
                  decoration: const InputDecoration(labelText: 'عنوان فاز'),
                ),
                const SizedBox(height: 10),
                OutlinedButton.icon(
                  onPressed: () async {
                    final picked = await showCampusDatePicker(
                      context: ctx,
                      initialDate: deadline,
                      firstDate:
                          DateTime.now().subtract(const Duration(days: 30)),
                      lastDate: DateTime.now().add(const Duration(days: 365)),
                    );
                    if (picked != null) {
                      setModalState(() => deadline = picked);
                    }
                  },
                  icon: const Icon(Icons.event_rounded, size: 18),
                  label: Text(
                      'تاریخ تحویل: ${PersianUtils.formatJalaliDate(deadline)}'),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: tasksCtrl,
                  maxLines: 3,
                  decoration: const InputDecoration(
                    labelText: 'تسک‌های فاز (هر تسک در یک خط)',
                  ),
                ),
                const SizedBox(height: 16),
                FilledButton(
                  onPressed: () {
                    if (titleCtrl.text.trim().isEmpty) return;
                    ref.read(campusProvider.notifier).addProjectPhase(
                          projectId: project.id,
                          title: titleCtrl.text.trim(),
                          deadline: deadline,
                          taskTitles: tasksCtrl.text.split('\n'),
                        );
                    Navigator.of(ctx).pop();
                  },
                  child: const Text('افزودن فاز'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _showAddExamSheet(
    BuildContext context,
    WidgetRef ref,
    Course course,
  ) {
    final titleCtrl = TextEditingController();
    final roomCtrl = TextEditingController(text: course.defaultRoom ?? '');
    final seatCtrl = TextEditingController();
    final topicsCtrl = TextEditingController();
    var examType = ExamType.midterm;
    var examDate = DateTime.now().add(const Duration(days: 10));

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
                Text('افزودن آزمون یا کوییز (${course.title})',
                    style: Theme.of(context).textTheme.titleLarge),
                const SizedBox(height: 14),
                TextField(
                  controller: titleCtrl,
                  decoration: const InputDecoration(
                    labelText: 'عنوان آزمون (مثال: میان‌ترم اول)',
                  ),
                ),
                const SizedBox(height: 10),
                DropdownButtonFormField<ExamType>(
                  initialValue: examType,
                  decoration: const InputDecoration(labelText: 'نوع آزمون'),
                  items: ExamType.values
                      .map((t) => DropdownMenuItem(
                            value: t,
                            child: Text(t.persianLabel),
                          ))
                      .toList(),
                  onChanged: (v) {
                    if (v != null) setModalState(() => examType = v);
                  },
                ),
                const SizedBox(height: 10),
                OutlinedButton.icon(
                  onPressed: () async {
                    final picked = await showCampusDatePicker(
                      context: ctx,
                      initialDate: examDate,
                      firstDate:
                          DateTime.now().subtract(const Duration(days: 30)),
                      lastDate: DateTime.now().add(const Duration(days: 365)),
                    );
                    if (picked != null) {
                      setModalState(() => examDate = picked);
                    }
                  },
                  icon: const Icon(Icons.event_rounded, size: 18),
                  label: Text(
                      'تاریخ آزمون: ${PersianUtils.formatJalaliDate(examDate)}'),
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      flex: 2,
                      child: TextField(
                        controller: roomCtrl,
                        decoration:
                            const InputDecoration(labelText: 'سالن / کلاس'),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: TextField(
                        controller: seatCtrl,
                        decoration:
                            const InputDecoration(labelText: 'صندلی (اختیاری)'),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: topicsCtrl,
                  decoration: const InputDecoration(
                      labelText: 'مباحث امتحانی (اختیاری)'),
                ),
                const SizedBox(height: 16),
                FilledButton(
                  onPressed: () {
                    if (titleCtrl.text.trim().isEmpty) return;
                    ref.read(campusProvider.notifier).addExam(
                          courseId: course.id,
                          title: titleCtrl.text.trim(),
                          examType: examType,
                          examDate: examDate,
                          classroom: roomCtrl.text.trim(),
                          seatNumber: seatCtrl.text.trim(),
                          topics: topicsCtrl.text.trim(),
                        );
                    Navigator.of(ctx).pop();
                  },
                  child: const Text('ثبت آزمون'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _showAddCourseEventSheet(
    BuildContext context,
    WidgetRef ref,
    Course course,
  ) {
    final titleCtrl = TextEditingController();
    final locationCtrl = TextEditingController(text: course.defaultRoom ?? '');
    var category = EventCategory.academic;
    var eventDate = DateTime.now().add(const Duration(days: 3));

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
                Text('ثبت رویداد برای ${course.title}',
                    style: Theme.of(context).textTheme.titleLarge),
                const SizedBox(height: 14),
                TextField(
                  controller: titleCtrl,
                  decoration: const InputDecoration(
                    labelText: 'عنوان رویداد (مثال: ارائه پروژه یا حل تمرین)',
                  ),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: locationCtrl,
                  decoration: const InputDecoration(labelText: 'مکان یا لینک'),
                ),
                const SizedBox(height: 10),
                OutlinedButton.icon(
                  onPressed: () async {
                    final picked = await showCampusDatePicker(
                      context: ctx,
                      initialDate: eventDate,
                      firstDate:
                          DateTime.now().subtract(const Duration(days: 30)),
                      lastDate: DateTime.now().add(const Duration(days: 365)),
                    );
                    if (picked != null) {
                      setModalState(() => eventDate = picked);
                    }
                  },
                  icon: const Icon(Icons.event_rounded, size: 18),
                  label: Text(
                      'تاریخ: ${PersianUtils.formatJalaliDate(eventDate)}'),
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
                          title: '${titleCtrl.text.trim()} (${course.title})',
                          category: category,
                          date: eventDate,
                          location: locationCtrl.text.trim().isEmpty
                              ? 'دانشگاه'
                              : locationCtrl.text.trim(),
                        );
                    Navigator.of(ctx).pop();
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('رویداد در تقویم دانشگاهی ثبت شد.'),
                      ),
                    );
                  },
                  child: const Text('ثبت در تقویم'),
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
            if (assignment.checklist.isNotEmpty) ...[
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
                      decoration:
                          item.isDone ? TextDecoration.lineThrough : null,
                    ),
                  ),
                  onChanged: (_) {
                    ref
                        .read(campusProvider.notifier)
                        .toggleChecklistItem(assignment.id, item.id);
                  },
                ),
              ),
            ],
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
  const _ProjectDetailCard({
    required this.project,
    required this.onAddPhase,
  });

  final CourseProject project;
  final VoidCallback onAddPhase;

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
            Align(
              alignment: AlignmentDirectional.centerEnd,
              child: TextButton.icon(
                onPressed: onAddPhase,
                icon: const Icon(Icons.add_rounded, size: 18),
                label: const Text('افزودن فاز جدید'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
