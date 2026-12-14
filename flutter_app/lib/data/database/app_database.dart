import 'dart:convert';
import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';
import '../models/campus_models.dart';

/// Local SQLite Schema matching DATABASE_SCHEMA.md (10 relational tables)
/// plus JSON backup exporter.
class AppDatabase {
  AppDatabase._();
  static final AppDatabase instance = AppDatabase._();

  static const int _dbVersion = 1;
  static const String _dbName = 'campuslife.db';
  Database? _db;

  Future<Database> get database async {
    if (_db != null) return _db!;
    final dbPath = await getDatabasesPath();
    _db = await openDatabase(
      p.join(dbPath, _dbName),
      version: _dbVersion,
      onConfigure: (db) async {
        await db.execute('PRAGMA foreign_keys = ON');
      },
      onCreate: _onCreate,
    );
    return _db!;
  }

  Future<void> _onCreate(Database db, int version) async {
    await db.execute('''
      CREATE TABLE semesters (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        title TEXT NOT NULL,
        start_date INTEGER NOT NULL,
        end_date INTEGER NOT NULL,
        is_archived INTEGER NOT NULL DEFAULT 0,
        gpa REAL,
        total_credits INTEGER NOT NULL DEFAULT 0,
        created_at INTEGER NOT NULL
      );
    ''');

    await db.execute('''
      CREATE TABLE courses (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        semester_id INTEGER NOT NULL REFERENCES semesters(id) ON DELETE CASCADE,
        title TEXT NOT NULL,
        code TEXT NOT NULL,
        instructor TEXT NOT NULL,
        credits INTEGER NOT NULL DEFAULT 3,
        color_hex TEXT NOT NULL,
        default_room TEXT,
        created_at INTEGER NOT NULL
      );
    ''');

    await db.execute('''
      CREATE TABLE timetable_sessions (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        course_id INTEGER NOT NULL REFERENCES courses(id) ON DELETE CASCADE,
        day_of_week INTEGER NOT NULL,
        start_time TEXT NOT NULL,
        end_time TEXT NOT NULL,
        classroom TEXT NOT NULL,
        repeat_weekly INTEGER NOT NULL DEFAULT 1
      );
    ''');

    await db.execute('''
      CREATE TABLE assignments (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        course_id INTEGER NOT NULL REFERENCES courses(id) ON DELETE CASCADE,
        title TEXT NOT NULL,
        description TEXT,
        original_deadline INTEGER NOT NULL,
        extended_deadline INTEGER,
        extension_reason TEXT,
        is_completed INTEGER NOT NULL DEFAULT 0,
        created_at INTEGER NOT NULL
      );
    ''');

    await db.execute('''
      CREATE TABLE checklist_items (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        assignment_id INTEGER NOT NULL REFERENCES assignments(id) ON DELETE CASCADE,
        title TEXT NOT NULL,
        is_done INTEGER NOT NULL DEFAULT 0,
        sort_order INTEGER NOT NULL DEFAULT 0
      );
    ''');

    await db.execute('''
      CREATE TABLE projects (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        course_id INTEGER NOT NULL REFERENCES courses(id) ON DELETE CASCADE,
        title TEXT NOT NULL,
        description TEXT,
        created_at INTEGER NOT NULL
      );
    ''');

    await db.execute('''
      CREATE TABLE project_phases (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        project_id INTEGER NOT NULL REFERENCES projects(id) ON DELETE CASCADE,
        phase_number INTEGER NOT NULL,
        title TEXT NOT NULL,
        deadline INTEGER NOT NULL,
        is_completed INTEGER NOT NULL DEFAULT 0
      );
    ''');

    await db.execute('''
      CREATE TABLE project_tasks (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        phase_id INTEGER NOT NULL REFERENCES project_phases(id) ON DELETE CASCADE,
        title TEXT NOT NULL,
        is_completed INTEGER NOT NULL DEFAULT 0
      );
    ''');

    await db.execute('''
      CREATE TABLE exams (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        course_id INTEGER NOT NULL REFERENCES courses(id) ON DELETE CASCADE,
        title TEXT NOT NULL,
        exam_type TEXT NOT NULL,
        exam_date INTEGER NOT NULL,
        classroom TEXT NOT NULL,
        seat_number TEXT,
        topics TEXT,
        prep_percent INTEGER NOT NULL DEFAULT 0
      );
    ''');

    await db.execute('''
      CREATE TABLE events (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        title TEXT NOT NULL,
        category TEXT NOT NULL,
        event_date INTEGER NOT NULL,
        location TEXT NOT NULL,
        has_reminder INTEGER NOT NULL DEFAULT 0,
        organizer TEXT
      );
    ''');
  }

  /// Generates clean JSON backup payload matching DATABASE_SCHEMA.md Section 3
  static String exportBackupJson({
    required List<Semester> semesters,
    required List<Course> courses,
    required List<TimetableSession> sessions,
    required List<Assignment> assignments,
    required List<CourseProject> projects,
    required List<Exam> exams,
    required List<CampusEvent> events,
  }) {
    final payload = {
      'app': 'CampusLife',
      'version': '1.0.0',
      'exportedAt': DateTime.now().toUtc().toIso8601String(),
      'semesters': semesters.map((sem) {
        final semCourses =
            courses.where((c) => c.semesterId == sem.id).map((course) {
          return {
            'id': course.id,
            'title': course.title,
            'code': course.code,
            'instructor': course.instructor,
            'credits': course.credits,
            'colorHex': course.colorHex,
            'sessions': sessions
                .where((s) => s.courseId == course.id)
                .map((s) => s.toJson())
                .toList(),
            'assignments': assignments
                .where((a) => a.courseId == course.id)
                .map((a) => a.toJson())
                .toList(),
            'projects': projects
                .where((p) => p.courseId == course.id)
                .map((p) => p.toJson())
                .toList(),
            'exams': exams
                .where((e) => e.courseId == course.id)
                .map((e) => e.toJson())
                .toList(),
          };
        }).toList();

        return {
          ...sem.toJson(),
          'courses': semCourses,
        };
      }).toList(),
      'events': events.map((e) => e.toJson()).toList(),
    };

    return const JsonEncoder.withIndent('  ').convert(payload);
  }
}
