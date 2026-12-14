import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../core/utils/persian_utils.dart';
import '../providers/campus_providers.dart';
import '../widgets/end_semester_dialog.dart';
import 'course_details_screen.dart';

/// SCR_07_Notifications
class NotificationsScreen extends ConsumerWidget {
  const NotificationsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final notifications = ref.watch(campusProvider).notifications;
    final scheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('یادآورها و اعلان‌ها'),
        actions: [
          TextButton(
            onPressed: () =>
                ref.read(campusProvider.notifier).markAllNotificationsRead(),
            child: const Text('خواندن همه'),
          ),
        ],
      ),
      body: ListView.separated(
        padding: const EdgeInsets.all(16),
        itemCount: notifications.length,
        separatorBuilder: (_, __) => const SizedBox(height: 10),
        itemBuilder: (context, index) {
          final item = notifications[index];
          final icon = switch (item.type) {
            'class' => Icons.class_outlined,
            'deadline' => Icons.assignment_late_outlined,
            'exam' => Icons.quiz_outlined,
            _ => Icons.backup_outlined,
          };
          return Card(
            child: ListTile(
              leading: CircleAvatar(
                backgroundColor: item.isUnread
                    ? scheme.primary.withValues(alpha: 0.14)
                    : scheme.surfaceContainerHigh,
                child: Icon(icon,
                    color: item.isUnread
                        ? scheme.primary
                        : scheme.onSurfaceVariant),
              ),
              title: Text(item.title),
              subtitle: Text(item.subtitle),
              trailing: Text(
                item.timeLabel,
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ),
          );
        },
      ),
    );
  }
}

/// SCR_08_SemesterManagement
class SemesterManagementScreen extends ConsumerWidget {
  const SemesterManagementScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(campusProvider);
    final active = state.activeSemester;
    final archived = state.semesters.where((s) => s.isArchived).toList();
    final scheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(title: const Text('مدیریت نیم‌سال‌ها')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text('ترم جاری', style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 10),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(active.title,
                      style: Theme.of(context).textTheme.titleMedium),
                  const SizedBox(height: 6),
                  Text(
                    '${PersianUtils.toPersianDigits(state.activeCourses.length)} درس · ${PersianUtils.toPersianDigits(state.activeCourses.fold<int>(0, (s, c) => s + c.credits))} واحد',
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                  const SizedBox(height: 14),
                  SizedBox(
                    width: double.infinity,
                    child: OutlinedButton.icon(
                      onPressed: () {
                        showDialog(
                          context: context,
                          builder: (_) => EndSemesterConfirmDialog(
                            currentSemesterTitle: active.title,
                            onConfirm: (nextTitle) {
                              ref
                                  .read(campusProvider.notifier)
                                  .archiveCurrentSemesterAndCreateNew(
                                      nextTitle);
                            },
                          ),
                        );
                      },
                      icon: const Icon(Icons.archive_outlined),
                      label: const Text('اتمام نیم‌سال'),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 22),
          Text('ترم‌های پیشین:', style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 10),
          ...archived.map(
            (sem) => Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Card(
                child: ListTile(
                  leading: Icon(Icons.history_edu_rounded, color: scheme.primary),
                  title: Text(sem.title),
                  subtitle: Text(
                    'معدل ${PersianUtils.toPersianDigits((sem.gpa ?? 0).toStringAsFixed(2))} · ${PersianUtils.toPersianDigits(sem.totalCredits)} واحد',
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// SCR_09_DataManagement
class DataManagementScreen extends ConsumerStatefulWidget {
  const DataManagementScreen({super.key});

  @override
  ConsumerState<DataManagementScreen> createState() =>
      _DataManagementScreenState();
}

class _DataManagementScreenState extends ConsumerState<DataManagementScreen> {
  String? _previewJson;

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(campusProvider);
    final scheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(title: const Text('مدیریت داده‌ها')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  Icon(Icons.verified_user_outlined,
                      size: 32, color: scheme.primary),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('حریم خصوصی محلی',
                            style: Theme.of(context).textTheme.titleMedium),
                        const SizedBox(height: 4),
                        Text(
                          'تمام داده‌ها روی گوشی شما ذخیره می‌شوند و بدون اینترنت در دسترس هستند.',
                          style: Theme.of(context).textTheme.bodyMedium,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 14),
          Card(
            child: ListTile(
              leading: Icon(Icons.sd_storage_outlined, color: scheme.primary),
              title: const Text('وضعیت حافظه'),
              subtitle: Text(
                '${PersianUtils.toPersianDigits(state.courses.length)} درس · ${PersianUtils.toPersianDigits(state.assignments.length)} تمرین · ${PersianUtils.toPersianDigits(state.events.length)} رویداد',
              ),
            ),
          ),
          const SizedBox(height: 16),
          FilledButton.icon(
            onPressed: () {
              final jsonStr =
                  ref.read(campusProvider.notifier).exportJsonBackup();
              setState(() => _previewJson = jsonStr);
              Clipboard.setData(ClipboardData(text: jsonStr));
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('فایل پشتیبان JSON تولید و در کلیپ‌بورد کپی شد.'),
                ),
              );
            },
            icon: const Icon(Icons.download_rounded),
            label: const Text('دریافت فایل JSON'),
          ),
          if (_previewJson != null) ...[
            const SizedBox(height: 16),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: SelectableText(
                  _previewJson!,
                  textDirection: TextDirection.ltr,
                  style: const TextStyle(fontFamily: 'monospace', fontSize: 12),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// SCR_10_GlobalSearch
class GlobalSearchScreen extends ConsumerStatefulWidget {
  const GlobalSearchScreen({super.key});

  @override
  ConsumerState<GlobalSearchScreen> createState() => _GlobalSearchScreenState();
}

class _GlobalSearchScreenState extends ConsumerState<GlobalSearchScreen> {
  String _query = '';
  String _scope = 'all'; // 'all' | 'courses' | 'assignments' | 'projects'

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(campusProvider);
    final q = _query.trim();

    final matchedCourses = state.activeCourses
        .where((c) => q.isEmpty || c.title.contains(q) || c.code.contains(q))
        .toList();
    final matchedAssignments = state.assignments
        .where((a) => q.isEmpty || a.title.contains(q))
        .toList();
    final matchedProjects = state.projects
        .where((p) => q.isEmpty || p.title.contains(q))
        .toList();

    return Scaffold(
      appBar: AppBar(title: const Text('جستجوی سراسری')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
            child: TextField(
              autofocus: true,
              onChanged: (v) => setState(() => _query = v),
              decoration: const InputDecoration(
                prefixIcon: Icon(Icons.search_rounded),
                hintText: 'جستجوی درس، تمرین یا پروژه...',
              ),
            ),
          ),
          SizedBox(
            height: 46,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              children: [
                for (final entry in const [
                  ('all', 'همه'),
                  ('courses', 'دروس'),
                  ('assignments', 'تمرین‌ها'),
                  ('projects', 'پروژه‌ها'),
                ])
                  Padding(
                    padding: const EdgeInsetsDirectional.only(end: 8),
                    child: ChoiceChip(
                      label: Text(entry.$2),
                      selected: _scope == entry.$1,
                      onSelected: (_) => setState(() => _scope = entry.$1),
                    ),
                  ),
              ],
            ),
          ),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                if (_scope == 'all' || _scope == 'courses')
                  ...matchedCourses.map((c) => Card(
                        margin: const EdgeInsets.only(bottom: 10),
                        child: ListTile(
                          title: Text(c.title),
                          subtitle: Text('درس · ${c.code} · ${c.instructor}'),
                          onTap: () {
                            Navigator.of(context).push(
                              MaterialPageRoute(
                                builder: (_) =>
                                    CourseDetailsScreen(courseId: c.id),
                              ),
                            );
                          },
                        ),
                      )),
                if (_scope == 'all' || _scope == 'assignments')
                  ...matchedAssignments.map((a) => Card(
                        margin: const EdgeInsets.only(bottom: 10),
                        child: ListTile(
                          title: Text(a.title),
                          subtitle: Text(
                              'تمرین · مهلت ${PersianUtils.formatShortJalali(a.effectiveDeadline)}'),
                          onTap: () {
                            Navigator.of(context).push(
                              MaterialPageRoute(
                                builder: (_) => CourseDetailsScreen(
                                  courseId: a.courseId,
                                  initialTab: 1,
                                ),
                              ),
                            );
                          },
                        ),
                      )),
                if (_scope == 'all' || _scope == 'projects')
                  ...matchedProjects.map((p) => Card(
                        margin: const EdgeInsets.only(bottom: 10),
                        child: ListTile(
                          title: Text(p.title),
                          subtitle: const Text('پروژه چندفازی'),
                          onTap: () {
                            Navigator.of(context).push(
                              MaterialPageRoute(
                                builder: (_) => CourseDetailsScreen(
                                  courseId: p.courseId,
                                  initialTab: 2,
                                ),
                              ),
                            );
                          },
                        ),
                      )),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
