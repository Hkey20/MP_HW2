import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../core/utils/persian_utils.dart';
import '../data/database/app_database.dart';
import '../data/models/campus_models.dart';
import '../data/seed_data.dart';

final sharedPreferencesProvider = Provider<SharedPreferences?>((ref) => null);

class CampusState {
  const CampusState({
    required this.profile,
    required this.semesters,
    required this.courses,
    required this.sessions,
    required this.assignments,
    required this.projects,
    required this.exams,
    required this.events,
    required this.notifications,
    required this.themeMode,
    required this.locale,
    required this.hasCompletedOnboarding,
    required this.isUnlocked,
    this.isAuthenticatingBiometric = false,
  });

  final StudentProfile profile;
  final List<Semester> semesters;
  final List<Course> courses;
  final List<TimetableSession> sessions;
  final List<Assignment> assignments;
  final List<CourseProject> projects;
  final List<Exam> exams;
  final List<CampusEvent> events;
  final List<AppNotification> notifications;
  final ThemeMode themeMode;
  final Locale locale;
  final bool hasCompletedOnboarding;
  final bool isUnlocked;
  final bool isAuthenticatingBiometric;

  Semester get activeSemester => semesters.firstWhere(
        (s) => !s.isArchived,
        orElse: () => semesters.first,
      );

  List<Course> get activeCourses =>
      courses.where((c) => c.semesterId == activeSemester.id).toList();

  CampusState copyWith({
    StudentProfile? profile,
    List<Semester>? semesters,
    List<Course>? courses,
    List<TimetableSession>? sessions,
    List<Assignment>? assignments,
    List<CourseProject>? projects,
    List<Exam>? exams,
    List<CampusEvent>? events,
    List<AppNotification>? notifications,
    ThemeMode? themeMode,
    Locale? locale,
    bool? hasCompletedOnboarding,
    bool? isUnlocked,
    bool? isAuthenticatingBiometric,
  }) {
    return CampusState(
      profile: profile ?? this.profile,
      semesters: semesters ?? this.semesters,
      courses: courses ?? this.courses,
      sessions: sessions ?? this.sessions,
      assignments: assignments ?? this.assignments,
      projects: projects ?? this.projects,
      exams: exams ?? this.exams,
      events: events ?? this.events,
      notifications: notifications ?? this.notifications,
      themeMode: themeMode ?? this.themeMode,
      locale: locale ?? this.locale,
      hasCompletedOnboarding:
          hasCompletedOnboarding ?? this.hasCompletedOnboarding,
      isUnlocked: isUnlocked ?? this.isUnlocked,
      isAuthenticatingBiometric:
          isAuthenticatingBiometric ?? this.isAuthenticatingBiometric,
    );
  }
}

class CampusNotifier extends Notifier<CampusState> {
  static const _kOnboardingKey = 'campus_onboarding_done';
  static const _kPinEnabledKey = 'campus_pin_enabled';
  static const _kPinCodeKey = 'campus_pin_code';
  static const _kBiometricEnabledKey = 'campus_biometric_enabled';
  static const _kThemeModeKey = 'campus_theme_mode';
  static const _kLocaleCodeKey = 'campus_locale_code';

  SharedPreferences? get _prefs => ref.read(sharedPreferencesProvider);

  @override
  CampusState build() {
    final prefs = ref.watch(sharedPreferencesProvider);
    final hasCompletedOnboarding = prefs?.getBool(_kOnboardingKey) ?? false;
    final pinEnabled =
        prefs?.getBool(_kPinEnabledKey) ?? SeedData.defaultProfile.pinEnabled;
    final pinCode =
        prefs?.getString(_kPinCodeKey) ?? SeedData.defaultProfile.pinCode;
    final biometricEnabled = prefs?.getBool(_kBiometricEnabledKey) ??
        SeedData.defaultProfile.biometricEnabled;
    final savedTheme = prefs?.getString(_kThemeModeKey);
    final themeMode = switch (savedTheme) {
      'dark' => ThemeMode.dark,
      'system' => ThemeMode.system,
      _ => ThemeMode.light,
    };
    final savedLocale = prefs?.getString(_kLocaleCodeKey) ?? 'fa';
    final locale = savedLocale == 'en'
        ? const Locale('en', 'US')
        : const Locale('fa', 'IR');

    final profile = SeedData.defaultProfile.copyWith(
      pinEnabled: pinEnabled,
      pinCode: pinCode,
      biometricEnabled: pinEnabled && biometricEnabled,
    );

    return CampusState(
      profile: profile,
      semesters: SeedData.semesters(),
      courses: SeedData.courses(),
      sessions: SeedData.sessions(),
      assignments: SeedData.assignments(),
      projects: SeedData.projects(),
      exams: SeedData.exams(),
      events: SeedData.events(),
      notifications: SeedData.notifications(),
      themeMode: themeMode,
      locale: locale,
      hasCompletedOnboarding: hasCompletedOnboarding,
      isUnlocked: !(hasCompletedOnboarding && pinEnabled),
    );
  }

  void completeOnboarding() {
    _prefs?.setBool(_kOnboardingKey, true);
    state = state.copyWith(hasCompletedOnboarding: true);
  }

  void setThemeMode(ThemeMode mode) {
    final code = switch (mode) {
      ThemeMode.dark => 'dark',
      ThemeMode.system => 'system',
      ThemeMode.light => 'light',
    };
    _prefs?.setString(_kThemeModeKey, code);
    state = state.copyWith(themeMode: mode);
  }

  void setLocale(Locale locale) {
    _prefs?.setString(_kLocaleCodeKey, locale.languageCode);
    state = state.copyWith(locale: locale);
  }

  bool unlockWithPin(String pin) {
    if (pin == state.profile.pinCode) {
      state = state.copyWith(isUnlocked: true);
      return true;
    }
    return false;
  }

  void unlockWithBiometrics() {
    state = state.copyWith(
      isUnlocked: true,
      isAuthenticatingBiometric: false,
    );
  }

  void setBiometricAuthInProgress(bool value) {
    state = state.copyWith(isAuthenticatingBiometric: value);
  }

  void lockApp() {
    if (state.profile.pinEnabled && !state.isAuthenticatingBiometric) {
      state = state.copyWith(isUnlocked: false);
    }
  }

  void enablePinLock(String newPin) {
    _prefs?.setBool(_kPinEnabledKey, true);
    _prefs?.setString(_kPinCodeKey, newPin);
    state = state.copyWith(
      profile: state.profile.copyWith(
        pinEnabled: true,
        pinCode: newPin,
      ),
    );
  }

  void changePin(String newPin) {
    _prefs?.setString(_kPinCodeKey, newPin);
    state = state.copyWith(
      profile: state.profile.copyWith(pinCode: newPin),
    );
  }

  void disablePinLock() {
    _prefs?.setBool(_kPinEnabledKey, false);
    _prefs?.setBool(_kBiometricEnabledKey, false);
    state = state.copyWith(
      profile: state.profile.copyWith(
        pinEnabled: false,
        biometricEnabled: false,
      ),
    );
  }

  void toggleBiometric(bool enabled) {
    _prefs?.setBool(_kBiometricEnabledKey, enabled);
    state = state.copyWith(
      profile: state.profile.copyWith(biometricEnabled: enabled),
    );
  }

  void toggleChecklistItem(int assignmentId, int itemId) {
    final updated = state.assignments.map((a) {
      if (a.id != assignmentId) return a;
      final items = a.checklist
          .map((item) =>
              item.id == itemId ? item.copyWith(isDone: !item.isDone) : item)
          .toList();
      final allDone = items.isNotEmpty && items.every((i) => i.isDone);
      return a.copyWith(checklist: items, isCompleted: allDone);
    }).toList();
    state = state.copyWith(assignments: updated);
  }

  void toggleAssignmentCompleted(int assignmentId) {
    final updated = state.assignments.map((a) {
      if (a.id != assignmentId) return a;
      return a.copyWith(isCompleted: !a.isCompleted);
    }).toList();
    state = state.copyWith(assignments: updated);
  }

  void extendAssignmentDeadline({
    required int assignmentId,
    required DateTime newDeadline,
    required String reason,
  }) {
    final updated = state.assignments.map((a) {
      if (a.id != assignmentId) return a;
      return a.copyWith(
        extendedDeadline: newDeadline,
        extensionReason: reason,
      );
    }).toList();
    state = state.copyWith(assignments: updated);
  }

  void toggleProjectTask(int projectId, int phaseId, int taskId) {
    final updated = state.projects.map((proj) {
      if (proj.id != projectId) return proj;
      final updatedPhases = proj.phases.map((phase) {
        if (phase.id != phaseId) return phase;
        final updatedTasks = phase.tasks
            .map((t) =>
                t.id == taskId ? t.copyWith(isCompleted: !t.isCompleted) : t)
            .toList();
        final phaseDone =
            updatedTasks.isNotEmpty && updatedTasks.every((t) => t.isCompleted);
        return phase.copyWith(tasks: updatedTasks, isCompleted: phaseDone);
      }).toList();
      return proj.copyWith(phases: updatedPhases);
    }).toList();
    state = state.copyWith(projects: updated);
  }

  void updateExamPrep(int examId, int percent) {
    final updated = state.exams.map((exam) {
      if (exam.id != examId) return exam;
      return exam.copyWith(prepPercent: percent.clamp(0, 100));
    }).toList();
    state = state.copyWith(exams: updated);
  }

  void addCourse({
    required String title,
    required String code,
    required String instructor,
    required int credits,
    required String colorHex,
    String? defaultRoom,
    List<({int dayOfWeek, String startTime, String endTime, String classroom})>
        initialSessions = const [],
  }) {
    final nextId =
        state.courses.fold<int>(0, (m, c) => c.id > m ? c.id : m) + 1;
    final course = Course(
      id: nextId,
      semesterId: state.activeSemester.id,
      title: title,
      code: code,
      instructor: instructor,
      credits: credits,
      colorHex: colorHex,
      defaultRoom: defaultRoom,
      createdAt: DateTime.now(),
    );

    var nextSessionId =
        state.sessions.fold<int>(0, (m, s) => s.id > m ? s.id : m) + 1;
    final createdSessions = initialSessions.map((entry) {
      final session = TimetableSession(
        id: nextSessionId++,
        courseId: nextId,
        dayOfWeek: entry.dayOfWeek,
        startTime: entry.startTime,
        endTime: entry.endTime,
        classroom: entry.classroom.isNotEmpty
            ? entry.classroom
            : (defaultRoom?.isNotEmpty == true ? defaultRoom! : 'کلاس نامشخص'),
      );
      return session;
    }).toList();

    state = state.copyWith(
      courses: [...state.courses, course],
      sessions: [...state.sessions, ...createdSessions],
    );
  }

  void addSession({
    required int courseId,
    required int dayOfWeek,
    required String startTime,
    required String endTime,
    required String classroom,
  }) {
    final nextId =
        state.sessions.fold<int>(0, (m, s) => s.id > m ? s.id : m) + 1;
    final session = TimetableSession(
      id: nextId,
      courseId: courseId,
      dayOfWeek: dayOfWeek,
      startTime: startTime,
      endTime: endTime,
      classroom: classroom.trim().isEmpty ? 'کلاس نامشخص' : classroom.trim(),
    );
    state = state.copyWith(sessions: [...state.sessions, session]);
  }

  void addAssignment({
    required int courseId,
    required String title,
    String? description,
    required DateTime deadline,
    List<String> checklistTitles = const [],
  }) {
    final nextId =
        state.assignments.fold<int>(0, (m, a) => a.id > m ? a.id : m) + 1;
    var nextItemId = state.assignments
            .expand((a) => a.checklist)
            .fold<int>(0, (m, c) => c.id > m ? c.id : m) +
        1;
    final checklist = checklistTitles
        .where((t) => t.trim().isNotEmpty)
        .toList()
        .asMap()
        .entries
        .map(
          (entry) => ChecklistItem(
            id: nextItemId++,
            assignmentId: nextId,
            title: entry.value.trim(),
            isDone: false,
            sortOrder: entry.key,
          ),
        )
        .toList();

    final assignment = Assignment(
      id: nextId,
      courseId: courseId,
      title: title.trim(),
      description:
          description?.trim().isEmpty == true ? null : description?.trim(),
      originalDeadline: deadline,
      isCompleted: false,
      createdAt: DateTime.now(),
      checklist: checklist,
    );
    state = state.copyWith(assignments: [...state.assignments, assignment]);
  }

  void addProject({
    required int courseId,
    required String title,
    String? description,
    required String initialPhaseTitle,
    required DateTime initialPhaseDeadline,
    List<String> taskTitles = const [],
  }) {
    final nextProjId =
        state.projects.fold<int>(0, (m, p) => p.id > m ? p.id : m) + 1;
    final nextPhaseId = state.projects
            .expand((p) => p.phases)
            .fold<int>(0, (m, ph) => ph.id > m ? ph.id : m) +
        1;
    var nextTaskId = state.projects
            .expand((p) => p.phases)
            .expand((ph) => ph.tasks)
            .fold<int>(0, (m, t) => t.id > m ? t.id : m) +
        1;

    final tasks = taskTitles
        .where((t) => t.trim().isNotEmpty)
        .map(
          (t) => ProjectTask(
            id: nextTaskId++,
            phaseId: nextPhaseId,
            title: t.trim(),
            isCompleted: false,
          ),
        )
        .toList();

    final project = CourseProject(
      id: nextProjId,
      courseId: courseId,
      title: title.trim(),
      description:
          description?.trim().isEmpty == true ? null : description?.trim(),
      createdAt: DateTime.now(),
      phases: [
        ProjectPhase(
          id: nextPhaseId,
          projectId: nextProjId,
          phaseNumber: 1,
          title: initialPhaseTitle.trim().isEmpty
              ? 'فاز ۱: شروع و طراحی'
              : initialPhaseTitle.trim(),
          deadline: initialPhaseDeadline,
          isCompleted: false,
          tasks: tasks,
        ),
      ],
    );
    state = state.copyWith(projects: [...state.projects, project]);
  }

  void addProjectPhase({
    required int projectId,
    required String title,
    required DateTime deadline,
    List<String> taskTitles = const [],
  }) {
    final nextPhaseId = state.projects
            .expand((p) => p.phases)
            .fold<int>(0, (m, ph) => ph.id > m ? ph.id : m) +
        1;
    var nextTaskId = state.projects
            .expand((p) => p.phases)
            .expand((ph) => ph.tasks)
            .fold<int>(0, (m, t) => t.id > m ? t.id : m) +
        1;

    final updated = state.projects.map((proj) {
      if (proj.id != projectId) return proj;
      final phaseNumber = proj.phases.length + 1;
      final tasks = taskTitles
          .where((t) => t.trim().isNotEmpty)
          .map(
            (t) => ProjectTask(
              id: nextTaskId++,
              phaseId: nextPhaseId,
              title: t.trim(),
              isCompleted: false,
            ),
          )
          .toList();
      final newPhase = ProjectPhase(
        id: nextPhaseId,
        projectId: projectId,
        phaseNumber: phaseNumber,
        title: title.trim(),
        deadline: deadline,
        isCompleted: false,
        tasks: tasks,
      );
      return proj.copyWith(phases: [...proj.phases, newPhase]);
    }).toList();
    state = state.copyWith(projects: updated);
  }

  void addExam({
    required int courseId,
    required String title,
    required ExamType examType,
    required DateTime examDate,
    required String classroom,
    String? seatNumber,
    String? topics,
  }) {
    final nextId = state.exams.fold<int>(0, (m, e) => e.id > m ? e.id : m) + 1;
    final exam = Exam(
      id: nextId,
      courseId: courseId,
      title: title.trim(),
      examType: examType,
      examDate: examDate,
      classroom: classroom.trim().isEmpty ? 'تالار امتحانات' : classroom.trim(),
      seatNumber:
          seatNumber?.trim().isEmpty == true ? null : seatNumber?.trim(),
      topics: topics?.trim().isEmpty == true ? null : topics?.trim(),
      prepPercent: 0,
    );
    state = state.copyWith(exams: [...state.exams, exam]);
  }

  void addEvent({
    required String title,
    required EventCategory category,
    required DateTime date,
    required String location,
    bool hasReminder = true,
  }) {
    final nextId = state.events.fold<int>(0, (m, e) => e.id > m ? e.id : m) + 1;
    final event = CampusEvent(
      id: nextId,
      title: title,
      category: category,
      eventDate: date,
      location: location,
      hasReminder: hasReminder,
    );
    state = state.copyWith(events: [...state.events, event]);
  }

  void toggleEventReminder(int eventId) {
    final updated = state.events
        .map((e) =>
            e.id == eventId ? e.copyWith(hasReminder: !e.hasReminder) : e)
        .toList();
    state = state.copyWith(events: updated);
  }

  void archiveCurrentSemesterAndCreateNew(String nextTitle) {
    final archivedList = state.semesters.map((s) {
      if (!s.isArchived) return s.copyWith(isArchived: true);
      return s;
    }).toList();
    final nextId = archivedList.fold<int>(0, (m, s) => s.id > m ? s.id : m) + 1;
    final now = DateTime.now();
    final nextSem = Semester(
      id: nextId,
      title: nextTitle,
      startDate: now,
      endDate: now.add(const Duration(days: 120)),
      isArchived: false,
      totalCredits: 0,
      createdAt: now,
    );
    state = state.copyWith(semesters: [nextSem, ...archivedList]);
  }

  void markAllNotificationsRead() {
    state = state.copyWith(
      notifications:
          state.notifications.map((n) => n.copyWith(isUnread: false)).toList(),
    );
  }

  String exportJsonBackup() {
    return AppDatabase.exportBackupJson(
      semesters: state.semesters,
      courses: state.courses,
      sessions: state.sessions,
      assignments: state.assignments,
      projects: state.projects,
      exams: state.exams,
      events: state.events,
    );
  }
}

final campusProvider =
    NotifierProvider<CampusNotifier, CampusState>(CampusNotifier.new);

final activeSemesterProvider = Provider<Semester>((ref) {
  return ref.watch(campusProvider).activeSemester;
});

final coursesListProvider = Provider<List<Course>>((ref) {
  return ref.watch(campusProvider).activeCourses;
});

final urgentTasksProvider = Provider<List<Assignment>>((ref) {
  final state = ref.watch(campusProvider);
  final now = DateTime.now();
  final threshold = now.add(const Duration(days: 3));
  final activeCourseIds = state.activeCourses.map((c) => c.id).toSet();
  return state.assignments.where((a) {
    if (!activeCourseIds.contains(a.courseId)) return false;
    if (a.isCompleted) return false;
    return a.effectiveDeadline.isBefore(threshold);
  }).toList()
    ..sort((a, b) => a.effectiveDeadline.compareTo(b.effectiveDeadline));
});

/// Weekly timetable matrix grouped by Saturday..Friday with overlap detection
final weeklyTimetableProvider = Provider<
    Map<
        int,
        List<
            ({
              TimetableSession session,
              Course course,
              bool hasConflict
            })>>>((ref) {
  final state = ref.watch(campusProvider);
  final courseMap = {for (final c in state.activeCourses) c.id: c};
  final map = <int,
      List<({TimetableSession session, Course course, bool hasConflict})>>{
    for (var d = 1; d <= 7; d++) d: [],
  };

  for (var day = 1; day <= 7; day++) {
    final daySessions = state.sessions
        .where((s) => s.dayOfWeek == day && courseMap.containsKey(s.courseId))
        .toList()
      ..sort((a, b) => PersianUtils.timeToMinutes(a.startTime)
          .compareTo(PersianUtils.timeToMinutes(b.startTime)));

    for (var i = 0; i < daySessions.length; i++) {
      final current = daySessions[i];
      final cStart = PersianUtils.timeToMinutes(current.startTime);
      final cEnd = PersianUtils.timeToMinutes(current.endTime);
      var conflict = false;
      for (var j = 0; j < daySessions.length; j++) {
        if (i == j) continue;
        final other = daySessions[j];
        final oStart = PersianUtils.timeToMinutes(other.startTime);
        final oEnd = PersianUtils.timeToMinutes(other.endTime);
        if (cStart < oEnd && cEnd > oStart) {
          conflict = true;
          break;
        }
      }
      map[day]!.add((
        session: current,
        course: courseMap[current.courseId]!,
        hasConflict: conflict,
      ));
    }
  }
  return map;
});

final themeModeProvider = Provider<ThemeMode>((ref) {
  return ref.watch(campusProvider).themeMode;
});

final localeProvider = Provider<Locale>((ref) {
  return ref.watch(campusProvider).locale;
});
