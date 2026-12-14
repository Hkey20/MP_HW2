import 'package:flutter/material.dart';
import '../core/theme/app_colors.dart';
import '../core/utils/persian_utils.dart';
import '../data/models/campus_models.dart';

class EmptyStateView extends StatelessWidget {
  const EmptyStateView({
    super.key,
    required this.icon,
    required this.title,
    required this.subtitle,
    this.actionLabel,
    this.onAction,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 64,
              height: 64,
              decoration: BoxDecoration(
                color: scheme.surfaceContainerHigh,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Icon(icon, size: 32, color: scheme.primary),
            ),
            const SizedBox(height: 16),
            Text(
              title,
              style: Theme.of(context).textTheme.titleMedium,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 6),
            Text(
              subtitle,
              style: Theme.of(context).textTheme.bodyMedium,
              textAlign: TextAlign.center,
            ),
            if (actionLabel != null && onAction != null) ...[
              const SizedBox(height: 16),
              FilledButton(
                onPressed: onAction,
                child: Text(actionLabel!),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class StatusLabel extends StatelessWidget {
  const StatusLabel({
    super.key,
    required this.label,
    required this.foreground,
    required this.background,
    this.icon,
  });

  final String label;
  final Color foreground;
  final Color background;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 14, color: foreground),
            const SizedBox(width: 4),
          ],
          Text(
            label,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: foreground,
                  fontWeight: FontWeight.w700,
                ),
          ),
        ],
      ),
    );
  }
}

class SessionCard extends StatelessWidget {
  const SessionCard({
    super.key,
    required this.course,
    required this.session,
    this.hasConflict = false,
    this.onTap,
  });

  final Course course;
  final TimetableSession session;
  final bool hasConflict;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final scheme = Theme.of(context).colorScheme;
    final conflictColor =
        isDark ? AppColors.overdueDark : AppColors.overdueLight;

    return Card(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: course.color.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(Icons.menu_book_rounded, color: course.color),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            course.title,
                            style: Theme.of(context).textTheme.titleMedium,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        if (hasConflict)
                          StatusLabel(
                            label: 'تداخل زمانی',
                            foreground: conflictColor,
                            background: isDark
                                ? AppColors.overdueBgDark
                                : AppColors.overdueBgLight,
                            icon: Icons.warning_amber_rounded,
                          ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${session.classroom} · ${course.instructor}',
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    PersianUtils.toPersianDigits(session.startTime),
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          color: scheme.primary,
                        ),
                  ),
                  Text(
                    'تا ${PersianUtils.toPersianDigits(session.endTime)}',
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class AssignmentCard extends StatelessWidget {
  const AssignmentCard({
    super.key,
    required this.assignment,
    required this.courseTitle,
    this.onTap,
    this.onExtend,
  });

  final Assignment assignment;
  final String courseTitle;
  final VoidCallback? onTap;
  final VoidCallback? onExtend;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final scheme = Theme.of(context).colorScheme;
    final status = assignment.statusAt(DateTime.now());

    final (fg, bg) = switch (status) {
      AssignmentStatus.overdue => (
          isDark ? AppColors.overdueDark : AppColors.overdueLight,
          isDark ? AppColors.overdueBgDark : AppColors.overdueBgLight,
        ),
      AssignmentStatus.extended => (
          isDark ? AppColors.extendedDark : AppColors.extendedLight,
          isDark ? AppColors.extendedBgDark : AppColors.extendedBgLight,
        ),
      AssignmentStatus.completed => (
          isDark ? AppColors.completedDark : AppColors.completedLight,
          isDark ? AppColors.completedBgDark : AppColors.completedBgLight,
        ),
      _ => (scheme.primary, scheme.surfaceContainerHigh),
    };

    final doneCount = assignment.completedChecklistCount;
    final totalCount = assignment.checklist.length;

    return Card(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      assignment.title,
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                  ),
                  StatusLabel(
                    label: status == AssignmentStatus.extended
                        ? 'تمدید تا ${PersianUtils.formatShortJalali(assignment.effectiveDeadline)}'
                        : status.persianLabel,
                    foreground: fg,
                    background: bg,
                  ),
                ],
              ),
              const SizedBox(height: 6),
              Text(
                '$courseTitle · مهلت: ${PersianUtils.formatShortJalali(assignment.effectiveDeadline)} · پیشرفت: ${PersianUtils.toPersianDigits(doneCount)} از ${PersianUtils.toPersianDigits(totalCount)}',
                style: Theme.of(context).textTheme.bodyMedium,
              ),
              const SizedBox(height: 12),
              ClipRRect(
                borderRadius: BorderRadius.circular(6),
                child: LinearProgressIndicator(
                  value: assignment.progress,
                  minHeight: 7,
                  backgroundColor: scheme.surfaceContainerHigh,
                  color: fg,
                ),
              ),
              if (onExtend != null && !assignment.isCompleted) ...[
                const SizedBox(height: 10),
                Align(
                  alignment: AlignmentDirectional.centerEnd,
                  child: TextButton.icon(
                    onPressed: onExtend,
                    icon: const Icon(Icons.schedule_rounded, size: 18),
                    label: const Text('تمدید مهلت'),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class ExamCountdownCard extends StatelessWidget {
  const ExamCountdownCard({
    super.key,
    required this.exam,
    required this.courseTitle,
    this.onTap,
  });

  final Exam exam;
  final String courseTitle;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final scheme = Theme.of(context).colorScheme;
    final daysLeft =
        exam.examDate.difference(DateTime.now()).inDays.clamp(0, 365);
    final urgentColor =
        isDark ? AppColors.overdueDark : AppColors.overdueLight;
    final urgentBg =
        isDark ? AppColors.overdueBgDark : AppColors.overdueBgLight;

    return Card(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Container(
                width: 62,
                padding: const EdgeInsets.symmetric(vertical: 10),
                decoration: BoxDecoration(
                  color: daysLeft <= 7 ? urgentBg : scheme.surfaceContainerHigh,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Column(
                  children: [
                    Text(
                      PersianUtils.toPersianDigits(daysLeft),
                      style:
                          Theme.of(context).textTheme.headlineMedium?.copyWith(
                                color: daysLeft <= 7
                                    ? urgentColor
                                    : scheme.primary,
                              ),
                    ),
                    Text(
                      'روز مانده',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: daysLeft <= 7
                                ? urgentColor
                                : scheme.onSurfaceVariant,
                          ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      exam.title,
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${PersianUtils.formatShortJalali(exam.examDate)} · ${exam.classroom}',
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                    if (exam.topics != null && exam.topics!.isNotEmpty) ...[
                      const SizedBox(height: 4),
                      Text(
                        'مبحث: ${exam.topics}',
                        style: Theme.of(context).textTheme.bodySmall,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
