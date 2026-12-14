import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../core/utils/persian_utils.dart';
import '../providers/campus_providers.dart';
import '../widgets/academic_cards.dart';
import '../widgets/extend_deadline_sheet.dart';
import 'course_details_screen.dart';
import 'secondary_screens.dart';

/// SCR_01_Dashboard
class DashboardScreen extends ConsumerWidget {
  const DashboardScreen({
    super.key,
    required this.onNavigateTab,
  });

  final void Function(int tabIndex) onNavigateTab;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(campusProvider);
    final urgent = ref.watch(urgentTasksProvider);
    final timetable = ref.watch(weeklyTimetableProvider);
    final scheme = Theme.of(context).colorScheme;

    final todayPersianDay = PersianUtils.dayOfWeekPersian(DateTime.now());
    final todaySessions = timetable[todayPersianDay] ?? const [];
    final activeCredits =
        state.activeCourses.fold<int>(0, (sum, c) => sum + c.credits);
    final activeAssignmentsCount = state.assignments
        .where((a) =>
            !a.isCompleted &&
            state.activeCourses.any((c) => c.id == a.courseId))
        .length;
    final unreadCount = state.notifications.where((n) => n.isUnread).length;
    final nextExam = state.exams.isNotEmpty ? state.exams.first : null;

    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'سلام، ${state.profile.fullName}',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            Text(
              PersianUtils.formatJalaliDate(DateTime.now()),
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ],
        ),
        actions: [
          IconButton(
            tooltip: 'جستجوی سراسری',
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => const GlobalSearchScreen()),
              );
            },
            icon: const Icon(Icons.search_rounded),
          ),
          IconButton(
            tooltip: 'اعلان‌ها',
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => const NotificationsScreen()),
              );
            },
            icon: Badge(
              isLabelVisible: unreadCount > 0,
              label: Text(PersianUtils.toPersianDigits(unreadCount)),
              child: const Icon(Icons.notifications_outlined),
            ),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // 3-KPI Summary Strip
          Row(
            children: [
              Expanded(
                child: _SummaryMetricCard(
                  label: 'معدل کل',
                  value: PersianUtils.toPersianDigits(
                      state.profile.gpa.toStringAsFixed(2)),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _SummaryMetricCard(
                  label: 'واحدهای جاری',
                  value:
                      '${PersianUtils.toPersianDigits(activeCredits)} واحد',
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _SummaryMetricCard(
                  label: 'تمرین‌های فعال',
                  value:
                      '${PersianUtils.toPersianDigits(activeAssignmentsCount)} تمرین',
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),

          // Today's Classes
          _SectionHeader(
            title: 'کلاس‌های امروز',
            actionLabel: 'مشاهده برنامه',
            onAction: () => onNavigateTab(1),
          ),
          const SizedBox(height: 10),
          if (todaySessions.isEmpty)
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  children: [
                    Icon(Icons.event_available_rounded, color: scheme.primary),
                    const SizedBox(width: 12),
                    const Expanded(
                      child: Text(
                          'امروز هیچ کلاسی در برنامه هفتگی شما ثبت نشده است.'),
                    ),
                  ],
                ),
              ),
            )
          else
            ...todaySessions.map(
              (entry) => Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: SessionCard(
                  course: entry.course,
                  session: entry.session,
                  hasConflict: entry.hasConflict,
                  onTap: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) =>
                            CourseDetailsScreen(courseId: entry.course.id),
                      ),
                    );
                  },
                ),
              ),
            ),

          const SizedBox(height: 16),

          // Urgent Deadlines
          _SectionHeader(
            title: 'مهلت‌ها و تکالیف',
            actionLabel: 'همه درس‌ها',
            onAction: () => onNavigateTab(2),
          ),
          const SizedBox(height: 10),
          if (urgent.isEmpty)
            const Card(
              child: Padding(
                padding: EdgeInsets.all(16),
                child: Text('تکلیف فوری در ۳ روز آینده وجود ندارد.'),
              ),
            )
          else
            ...urgent.map((assignment) {
              final course = state.courses.firstWhere(
                (c) => c.id == assignment.courseId,
                orElse: () => state.courses.first,
              );
              return Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: AssignmentCard(
                  assignment: assignment,
                  courseTitle: course.title,
                  onTap: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => CourseDetailsScreen(
                          courseId: course.id,
                          initialTab: 1,
                        ),
                      ),
                    );
                  },
                  onExtend: () {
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
                ),
              );
            }),

          if (nextExam != null) ...[
            const SizedBox(height: 16),
            _SectionHeader(
              title: 'آزمون پیش‌رو',
              actionLabel: 'تقویم',
              onAction: () => onNavigateTab(3),
            ),
            const SizedBox(height: 10),
            ExamCountdownCard(
              exam: nextExam,
              courseTitle: state.courses
                  .firstWhere((c) => c.id == nextExam.courseId,
                      orElse: () => state.courses.first)
                  .title,
              onTap: () {
                Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) => CourseDetailsScreen(
                      courseId: nextExam.courseId,
                      initialTab: 3,
                    ),
                  ),
                );
              },
            ),
          ],
        ],
      ),
    );
  }
}

class _SummaryMetricCard extends StatelessWidget {
  const _SummaryMetricCard({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Card(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              label,
              style: Theme.of(context).textTheme.bodySmall,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: 6),
            Text(
              value,
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    color: scheme.primary,
                  ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  const _SectionHeader({
    required this.title,
    required this.actionLabel,
    required this.onAction,
  });

  final String title;
  final String actionLabel;
  final VoidCallback onAction;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(title, style: Theme.of(context).textTheme.titleLarge),
        TextButton(
          onPressed: onAction,
          child: Text('$actionLabel >'),
        ),
      ],
    );
  }
}
