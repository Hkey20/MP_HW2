import 'package:flutter/material.dart';

enum AssignmentStatus {
  completed('تکمیل‌شده'),
  overdue('مهلت گذشته'),
  extended('تمدید شده'),
  inProgress('در حال انجام'),
  notStarted('شروع نشده');

  const AssignmentStatus(this.persianLabel);
  final String persianLabel;
}

enum ExamType {
  midterm('میان‌ترم'),
  finalExam('پایان‌ترم'),
  quiz('کوییز');

  const ExamType(this.persianLabel);
  final String persianLabel;

  static ExamType fromCode(String code) {
    return switch (code) {
      'midterm' => ExamType.midterm,
      'final' => ExamType.finalExam,
      _ => ExamType.quiz,
    };
  }

  String get code => switch (this) {
        ExamType.midterm => 'midterm',
        ExamType.finalExam => 'final',
        ExamType.quiz => 'quiz',
      };
}

enum EventCategory {
  academic('آموزشی'),
  workshop('کارگاه'),
  seminar('سمینار'),
  cultural('فرهنگی'),
  sports('ورزشی'),
  personal('شخصی'),
  other('سایر');

  const EventCategory(this.persianLabel);
  final String persianLabel;

  static EventCategory fromCode(String code) {
    return EventCategory.values.firstWhere(
      (e) => e.name == code,
      orElse: () => EventCategory.other,
    );
  }
}

class StudentProfile {
  const StudentProfile({
    required this.fullName,
    required this.studentId,
    required this.major,
    required this.gpa,
    this.pinCode = '1234',
    this.pinEnabled = true,
    this.biometricEnabled = true,
  });

  final String fullName;
  final String studentId;
  final String major;
  final double gpa;
  final String pinCode;
  final bool pinEnabled;
  final bool biometricEnabled;

  StudentProfile copyWith({
    String? fullName,
    String? studentId,
    String? major,
    double? gpa,
    String? pinCode,
    bool? pinEnabled,
    bool? biometricEnabled,
  }) {
    return StudentProfile(
      fullName: fullName ?? this.fullName,
      studentId: studentId ?? this.studentId,
      major: major ?? this.major,
      gpa: gpa ?? this.gpa,
      pinCode: pinCode ?? this.pinCode,
      pinEnabled: pinEnabled ?? this.pinEnabled,
      biometricEnabled: biometricEnabled ?? this.biometricEnabled,
    );
  }
}

class Semester {
  const Semester({
    required this.id,
    required this.title,
    required this.startDate,
    required this.endDate,
    required this.isArchived,
    this.gpa,
    required this.totalCredits,
    required this.createdAt,
  });

  final int id;
  final String title;
  final DateTime startDate;
  final DateTime endDate;
  final bool isArchived;
  final double? gpa;
  final int totalCredits;
  final DateTime createdAt;

  Semester copyWith({
    int? id,
    String? title,
    DateTime? startDate,
    DateTime? endDate,
    bool? isArchived,
    double? gpa,
    int? totalCredits,
    DateTime? createdAt,
  }) {
    return Semester(
      id: id ?? this.id,
      title: title ?? this.title,
      startDate: startDate ?? this.startDate,
      endDate: endDate ?? this.endDate,
      isArchived: isArchived ?? this.isArchived,
      gpa: gpa ?? this.gpa,
      totalCredits: totalCredits ?? this.totalCredits,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'startDate': startDate.millisecondsSinceEpoch,
        'endDate': endDate.millisecondsSinceEpoch,
        'isArchived': isArchived,
        'gpa': gpa,
        'totalCredits': totalCredits,
      };
}

class Course {
  const Course({
    required this.id,
    required this.semesterId,
    required this.title,
    required this.code,
    required this.instructor,
    required this.credits,
    required this.colorHex,
    this.defaultRoom,
    required this.createdAt,
  });

  final int id;
  final int semesterId;
  final String title;
  final String code;
  final String instructor;
  final int credits;
  final String colorHex;
  final String? defaultRoom;
  final DateTime createdAt;

  Color get color {
    final cleaned = colorHex.replaceFirst('#', '');
    return Color(int.parse('FF$cleaned', radix: 16));
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'semesterId': semesterId,
        'title': title,
        'code': code,
        'instructor': instructor,
        'credits': credits,
        'colorHex': colorHex,
        'defaultRoom': defaultRoom,
      };
}

class TimetableSession {
  const TimetableSession({
    required this.id,
    required this.courseId,
    required this.dayOfWeek,
    required this.startTime,
    required this.endTime,
    required this.classroom,
    this.repeatWeekly = true,
  });

  final int id;
  final int courseId;
  final int dayOfWeek; // 1 = Saturday .. 7 = Friday
  final String startTime; // "08:00"
  final String endTime; // "10:00"
  final String classroom;
  final bool repeatWeekly;

  Map<String, dynamic> toJson() => {
        'id': id,
        'courseId': courseId,
        'dayOfWeek': dayOfWeek,
        'startTime': startTime,
        'endTime': endTime,
        'classroom': classroom,
        'repeatWeekly': repeatWeekly,
      };
}

class ChecklistItem {
  const ChecklistItem({
    required this.id,
    required this.assignmentId,
    required this.title,
    required this.isDone,
    required this.sortOrder,
  });

  final int id;
  final int assignmentId;
  final String title;
  final bool isDone;
  final int sortOrder;

  ChecklistItem copyWith({bool? isDone, String? title}) => ChecklistItem(
        id: id,
        assignmentId: assignmentId,
        title: title ?? this.title,
        isDone: isDone ?? this.isDone,
        sortOrder: sortOrder,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'isDone': isDone,
        'sortOrder': sortOrder,
      };
}

class Assignment {
  const Assignment({
    required this.id,
    required this.courseId,
    required this.title,
    this.description,
    required this.originalDeadline,
    this.extendedDeadline,
    this.extensionReason,
    required this.isCompleted,
    required this.createdAt,
    this.checklist = const [],
  });

  final int id;
  final int courseId;
  final String title;
  final String? description;
  final DateTime originalDeadline;
  final DateTime? extendedDeadline;
  final String? extensionReason;
  final bool isCompleted;
  final DateTime createdAt;
  final List<ChecklistItem> checklist;

  DateTime get effectiveDeadline => extendedDeadline ?? originalDeadline;

  int get completedChecklistCount =>
      checklist.where((item) => item.isDone).length;

  double get progress {
    if (isCompleted) return 1.0;
    if (checklist.isEmpty) return 0.0;
    return completedChecklistCount / checklist.length;
  }

  /// Computed Status Rule from DATABASE_SCHEMA.md Section 2.4
  AssignmentStatus statusAt(DateTime now) {
    if (isCompleted) return AssignmentStatus.completed;
    if (now.isAfter(effectiveDeadline)) return AssignmentStatus.overdue;
    if (extendedDeadline != null && !now.isAfter(extendedDeadline!)) {
      return AssignmentStatus.extended;
    }
    if (checklist.any((item) => item.isDone)) {
      return AssignmentStatus.inProgress;
    }
    return AssignmentStatus.notStarted;
  }

  Assignment copyWith({
    DateTime? extendedDeadline,
    String? extensionReason,
    bool? isCompleted,
    List<ChecklistItem>? checklist,
  }) {
    return Assignment(
      id: id,
      courseId: courseId,
      title: title,
      description: description,
      originalDeadline: originalDeadline,
      extendedDeadline: extendedDeadline ?? this.extendedDeadline,
      extensionReason: extensionReason ?? this.extensionReason,
      isCompleted: isCompleted ?? this.isCompleted,
      createdAt: createdAt,
      checklist: checklist ?? this.checklist,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'courseId': courseId,
        'title': title,
        'description': description,
        'originalDeadline': originalDeadline.millisecondsSinceEpoch,
        'extendedDeadline': extendedDeadline?.millisecondsSinceEpoch,
        'extensionReason': extensionReason,
        'isCompleted': isCompleted,
        'checklist': checklist.map((c) => c.toJson()).toList(),
      };
}

class ProjectTask {
  const ProjectTask({
    required this.id,
    required this.phaseId,
    required this.title,
    required this.isCompleted,
  });

  final int id;
  final int phaseId;
  final String title;
  final bool isCompleted;

  ProjectTask copyWith({bool? isCompleted}) => ProjectTask(
        id: id,
        phaseId: phaseId,
        title: title,
        isCompleted: isCompleted ?? this.isCompleted,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'isCompleted': isCompleted,
      };
}

class ProjectPhase {
  const ProjectPhase({
    required this.id,
    required this.projectId,
    required this.phaseNumber,
    required this.title,
    required this.deadline,
    required this.isCompleted,
    this.tasks = const [],
  });

  final int id;
  final int projectId;
  final int phaseNumber;
  final String title;
  final DateTime deadline;
  final bool isCompleted;
  final List<ProjectTask> tasks;

  double get progress {
    if (isCompleted) return 1.0;
    if (tasks.isEmpty) return 0.0;
    return tasks.where((t) => t.isCompleted).length / tasks.length;
  }

  ProjectPhase copyWith({
    bool? isCompleted,
    List<ProjectTask>? tasks,
  }) =>
      ProjectPhase(
        id: id,
        projectId: projectId,
        phaseNumber: phaseNumber,
        title: title,
        deadline: deadline,
        isCompleted: isCompleted ?? this.isCompleted,
        tasks: tasks ?? this.tasks,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'phaseNumber': phaseNumber,
        'title': title,
        'deadline': deadline.millisecondsSinceEpoch,
        'isCompleted': isCompleted,
        'tasks': tasks.map((t) => t.toJson()).toList(),
      };
}

class CourseProject {
  const CourseProject({
    required this.id,
    required this.courseId,
    required this.title,
    this.description,
    required this.createdAt,
    this.phases = const [],
  });

  final int id;
  final int courseId;
  final String title;
  final String? description;
  final DateTime createdAt;
  final List<ProjectPhase> phases;

  double get overallProgress {
    if (phases.isEmpty) return 0.0;
    final total = phases.fold<double>(0, (sum, p) => sum + p.progress);
    return total / phases.length;
  }

  CourseProject copyWith({List<ProjectPhase>? phases}) => CourseProject(
        id: id,
        courseId: courseId,
        title: title,
        description: description,
        createdAt: createdAt,
        phases: phases ?? this.phases,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'courseId': courseId,
        'title': title,
        'description': description,
        'phases': phases.map((p) => p.toJson()).toList(),
      };
}

class Exam {
  const Exam({
    required this.id,
    required this.courseId,
    required this.title,
    required this.examType,
    required this.examDate,
    required this.classroom,
    this.seatNumber,
    this.topics,
    required this.prepPercent,
  });

  final int id;
  final int courseId;
  final String title;
  final ExamType examType;
  final DateTime examDate;
  final String classroom;
  final String? seatNumber;
  final String? topics;
  final int prepPercent;

  Exam copyWith({int? prepPercent}) => Exam(
        id: id,
        courseId: courseId,
        title: title,
        examType: examType,
        examDate: examDate,
        classroom: classroom,
        seatNumber: seatNumber,
        topics: topics,
        prepPercent: prepPercent ?? this.prepPercent,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'courseId': courseId,
        'title': title,
        'examType': examType.code,
        'examDate': examDate.millisecondsSinceEpoch,
        'classroom': classroom,
        'seatNumber': seatNumber,
        'topics': topics,
        'prepPercent': prepPercent,
      };
}

class CampusEvent {
  const CampusEvent({
    required this.id,
    required this.title,
    required this.category,
    required this.eventDate,
    required this.location,
    this.hasReminder = false,
    this.organizer,
  });

  final int id;
  final String title;
  final EventCategory category;
  final DateTime eventDate;
  final String location;
  final bool hasReminder;
  final String? organizer;

  CampusEvent copyWith({bool? hasReminder}) => CampusEvent(
        id: id,
        title: title,
        category: category,
        eventDate: eventDate,
        location: location,
        hasReminder: hasReminder ?? this.hasReminder,
        organizer: organizer,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'category': category.name,
        'eventDate': eventDate.millisecondsSinceEpoch,
        'location': location,
        'hasReminder': hasReminder,
        'organizer': organizer,
      };
}

class AppNotification {
  const AppNotification({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.timeLabel,
    required this.isUnread,
    required this.type,
  });

  final int id;
  final String title;
  final String subtitle;
  final String timeLabel;
  final bool isUnread;
  final String type; // 'class' | 'deadline' | 'exam' | 'backup'

  AppNotification copyWith({bool? isUnread}) => AppNotification(
        id: id,
        title: title,
        subtitle: subtitle,
        timeLabel: timeLabel,
        isUnread: isUnread ?? this.isUnread,
        type: type,
      );
}
