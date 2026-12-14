import 'models/campus_models.dart';

/// Pre-populated realistic Persian academic data matching CampusLife_inspect.figcraft
abstract final class SeedData {
  static final DateTime _now = DateTime.now();

  static const StudentProfile defaultProfile = StudentProfile(
    fullName: 'حسین احمدی',
    studentId: '99102345',
    major: 'مهندسی کامپیوتر',
    gpa: 18.45,
    pinCode: '1234',
    pinEnabled: false,
    biometricEnabled: false,
  );

  static List<Semester> semesters() => [
        Semester(
          id: 1,
          title: 'نیم‌سال اول ۱۴۰۵-۱۴۰۶',
          startDate: _now.subtract(const Duration(days: 45)),
          endDate: _now.add(const Duration(days: 90)),
          isArchived: false,
          gpa: 18.45,
          totalCredits: 18,
          createdAt: _now.subtract(const Duration(days: 50)),
        ),
        Semester(
          id: 2,
          title: 'نیم‌سال دوم ۱۴۰۴-۱۴۰۵',
          startDate: _now.subtract(const Duration(days: 220)),
          endDate: _now.subtract(const Duration(days: 90)),
          isArchived: true,
          gpa: 18.20,
          totalCredits: 20,
          createdAt: _now.subtract(const Duration(days: 230)),
        ),
        Semester(
          id: 3,
          title: 'نیم‌سال اول ۱۴۰۴-۱۴۰۵',
          startDate: _now.subtract(const Duration(days: 380)),
          endDate: _now.subtract(const Duration(days: 240)),
          isArchived: true,
          gpa: 17.90,
          totalCredits: 17,
          createdAt: _now.subtract(const Duration(days: 390)),
        ),
      ];

  static List<Course> courses() => [
        Course(
          id: 1,
          semesterId: 1,
          title: 'ساختمان داده‌ها و الگوریتم‌ها',
          code: 'CE204',
          instructor: 'دکتر علیرضا محمدی',
          credits: 3,
          colorHex: '#2563EB',
          defaultRoom: 'کلاس ۱۰۲ مهندسی',
          createdAt: _now.subtract(const Duration(days: 40)),
        ),
        Course(
          id: 2,
          semesterId: 1,
          title: 'سیستم‌های عامل',
          code: 'CE301',
          instructor: 'دکتر حسینی',
          credits: 3,
          colorHex: '#0D9488',
          defaultRoom: 'کلاس ۲۰۴',
          createdAt: _now.subtract(const Duration(days: 40)),
        ),
        Course(
          id: 3,
          semesterId: 1,
          title: 'پایگاه داده‌ها',
          code: 'CE312',
          instructor: 'دکتر کریمی',
          credits: 3,
          colorHex: '#7C3AED',
          defaultRoom: 'کلاس ۳۰۵',
          createdAt: _now.subtract(const Duration(days: 40)),
        ),
        Course(
          id: 4,
          semesterId: 1,
          title: 'شبکه‌های کامپیوتری',
          code: 'CE322',
          instructor: 'مهندس اکبری',
          credits: 3,
          colorHex: '#D97706',
          defaultRoom: 'تالار ۱',
          createdAt: _now.subtract(const Duration(days: 40)),
        ),
        Course(
          id: 5,
          semesterId: 1,
          title: 'برنامه‌سازی موبایل',
          code: 'CE418',
          instructor: 'دکتر رضایی',
          credits: 3,
          colorHex: '#E11D48',
          defaultRoom: 'آزمایشگاه نرم‌افزار',
          createdAt: _now.subtract(const Duration(days: 40)),
        ),
      ];

  static List<TimetableSession> sessions() => [
        const TimetableSession(
          id: 1,
          courseId: 1,
          dayOfWeek: 1, // شنبه
          startTime: '08:00',
          endTime: '10:00',
          classroom: 'کلاس ۱۰۲ مهندسی',
        ),
        const TimetableSession(
          id: 2,
          courseId: 1,
          dayOfWeek: 3, // دوشنبه
          startTime: '08:00',
          endTime: '10:00',
          classroom: 'کلاس ۱۰۲ مهندسی',
        ),
        const TimetableSession(
          id: 3,
          courseId: 2,
          dayOfWeek: 3, // دوشنبه
          startTime: '13:30',
          endTime: '15:30',
          classroom: 'کلاس ۲۰۴',
        ),
        const TimetableSession(
          id: 4,
          courseId: 2,
          dayOfWeek: 5, // چهارشنبه
          startTime: '13:30',
          endTime: '15:30',
          classroom: 'کلاس ۲۰۴',
        ),
        const TimetableSession(
          id: 5,
          courseId: 3,
          dayOfWeek: 2, // یکشنبه
          startTime: '10:00',
          endTime: '12:00',
          classroom: 'کلاس ۳۰۵',
        ),
        const TimetableSession(
          id: 6,
          courseId: 3,
          dayOfWeek: 4, // سه‌شنبه
          startTime: '10:00',
          endTime: '12:00',
          classroom: 'کلاس ۳۰۵',
        ),
        const TimetableSession(
          id: 7,
          courseId: 4,
          dayOfWeek: 4, // سه‌شنبه
          startTime: '14:00',
          endTime: '16:00',
          classroom: 'تالار ۱',
        ),
        const TimetableSession(
          id: 8,
          courseId: 5,
          dayOfWeek: 1, // شنبه
          startTime: '14:00',
          endTime: '16:00',
          classroom: 'آزمایشگاه نرم‌افزار',
        ),
      ];

  static List<Assignment> assignments() => [
        Assignment(
          id: 1,
          courseId: 1,
          title: 'تمرین ۳: درخت جستجو و AVL',
          description: 'پیاده‌سازی درج، حذف، پیمایش و چرخش‌های تعادل AVL.',
          originalDeadline: _now.add(const Duration(days: 1)),
          extendedDeadline: _now.add(const Duration(days: 4)),
          extensionReason: 'هماهنگی با استاد جهت تکمیل پیاده‌سازی',
          isCompleted: false,
          createdAt: _now.subtract(const Duration(days: 6)),
          checklist: const [
            ChecklistItem(
              id: 1,
              assignmentId: 1,
              title: 'سوال ۱: درج و حذف در BST',
              isDone: true,
              sortOrder: 0,
            ),
            ChecklistItem(
              id: 2,
              assignmentId: 1,
              title: 'سوال ۲: پیمایش درخت',
              isDone: true,
              sortOrder: 1,
            ),
            ChecklistItem(
              id: 3,
              assignmentId: 1,
              title: 'سوال ۳: چرخش‌های AVL',
              isDone: false,
              sortOrder: 2,
            ),
          ],
        ),
        Assignment(
          id: 2,
          courseId: 2,
          title: 'تمرین ۲: همگام‌سازی نخ‌ها و سمافور',
          description: 'حل مسئله تولیدکننده-مصرف‌کننده با Mutex و Semaphore.',
          originalDeadline: _now.add(const Duration(days: 2)),
          isCompleted: false,
          createdAt: _now.subtract(const Duration(days: 5)),
          checklist: const [
            ChecklistItem(
              id: 4,
              assignmentId: 2,
              title: 'پیاده‌سازی بافر حلقوی',
              isDone: true,
              sortOrder: 0,
            ),
            ChecklistItem(
              id: 5,
              assignmentId: 2,
              title: 'تست جلوگیری از بن‌بست',
              isDone: false,
              sortOrder: 1,
            ),
          ],
        ),
        Assignment(
          id: 3,
          courseId: 4,
          title: 'تمرین ۱: تحلیل بسته‌های TCP/UDP',
          description: 'بررسی هدرها با Wireshark و نوشتن کلاینت سوکت.',
          originalDeadline: _now.subtract(const Duration(hours: 12)),
          isCompleted: false,
          createdAt: _now.subtract(const Duration(days: 10)),
          checklist: const [
            ChecklistItem(
              id: 6,
              assignmentId: 3,
              title: 'ثبت ترافیک HTTP',
              isDone: false,
              sortOrder: 0,
            ),
          ],
        ),
        Assignment(
          id: 4,
          courseId: 5,
          title: 'تمرین ۲: پیاده‌سازی رابط کاربری CampusLife',
          description: 'تبدیل طرح Figcraft به صفحات کامل فلاتر.',
          originalDeadline: _now.add(const Duration(days: 6)),
          isCompleted: false,
          createdAt: _now.subtract(const Duration(days: 3)),
          checklist: const [
            ChecklistItem(
              id: 7,
              assignmentId: 4,
              title: 'طراحی سیستم رنگ روشن و تاریک',
              isDone: true,
              sortOrder: 0,
            ),
            ChecklistItem(
              id: 8,
              assignmentId: 4,
              title: 'پیاده‌سازی صفحات اصلی RTL',
              isDone: true,
              sortOrder: 1,
            ),
          ],
        ),
      ];

  static List<CourseProject> projects() => [
        CourseProject(
          id: 1,
          courseId: 2,
          title: 'طراحی و پیاده‌سازی سیستم فایل',
          description: 'پروژه گروهی شبیه‌سازی فایل‌سیستم ساده با inode.',
          createdAt: _now.subtract(const Duration(days: 20)),
          phases: [
            ProjectPhase(
              id: 1,
              projectId: 1,
              phaseNumber: 1,
              title: 'فاز ۱: ساختار پایه دیسک و inode',
              deadline: _now.add(const Duration(days: 9)),
              isCompleted: false,
              tasks: const [
                ProjectTask(
                  id: 1,
                  phaseId: 1,
                  title: 'طراحی سوپربلاک و جدول inode',
                  isCompleted: true,
                ),
                ProjectTask(
                  id: 2,
                  phaseId: 1,
                  title: 'عملیات خواندن و نوشتن بلوک‌ها',
                  isCompleted: false,
                ),
              ],
            ),
            ProjectPhase(
              id: 2,
              projectId: 1,
              phaseNumber: 2,
              title: 'فاز ۲: دایرکتوری و مجوزهای دسترسی',
              deadline: _now.add(const Duration(days: 25)),
              isCompleted: false,
              tasks: const [
                ProjectTask(
                  id: 3,
                  phaseId: 2,
                  title: 'مدیریت مسیرهای تو در تو',
                  isCompleted: false,
                ),
              ],
            ),
          ],
        ),
        CourseProject(
          id: 2,
          courseId: 3,
          title: 'سامانه رزرو آنلاین آزمایشگاه',
          description: 'طراحی ER، نرمال‌سازی و کوئری‌های SQL.',
          createdAt: _now.subtract(const Duration(days: 15)),
          phases: [
            ProjectPhase(
              id: 3,
              projectId: 2,
              phaseNumber: 1,
              title: 'فاز ۱: مدل ER و جداول',
              deadline: _now.subtract(const Duration(days: 2)),
              isCompleted: true,
              tasks: const [
                ProjectTask(
                  id: 4,
                  phaseId: 3,
                  title: 'طراحی نمودار ER نهایی',
                  isCompleted: true,
                ),
              ],
            ),
            ProjectPhase(
              id: 4,
              projectId: 2,
              phaseNumber: 2,
              title: 'فاز ۲: ایندکس‌گذاری و بهینه‌سازی',
              deadline: _now.add(const Duration(days: 14)),
              isCompleted: false,
              tasks: const [
                ProjectTask(
                  id: 5,
                  phaseId: 4,
                  title: 'نوشتن تریگرها و ویوها',
                  isCompleted: false,
                ),
              ],
            ),
          ],
        ),
      ];

  static List<Exam> exams() => [
        Exam(
          id: 1,
          courseId: 2,
          title: 'میان‌ترم سیستم‌های عامل',
          examType: ExamType.midterm,
          examDate: _now.add(const Duration(days: 5)),
          classroom: 'تالار ۲',
          seatNumber: '۱۲۴',
          topics: 'زمان‌بندی CPU، نخ‌ها و بن‌بست',
          prepPercent: 65,
        ),
        Exam(
          id: 2,
          courseId: 1,
          title: 'کوییز درخت‌های متعادل',
          examType: ExamType.quiz,
          examDate: _now.add(const Duration(days: 8)),
          classroom: 'کلاس ۱۰۲ مهندسی',
          seatNumber: '۳۸',
          topics: 'درخت AVL و Red-Black',
          prepPercent: 80,
        ),
        Exam(
          id: 3,
          courseId: 3,
          title: 'میان‌ترم پایگاه داده‌ها',
          examType: ExamType.midterm,
          examDate: _now.add(const Duration(days: 12)),
          classroom: 'تالار ابوریحان',
          seatNumber: '۴۲',
          topics: 'جبر رابطه‌ای و SQL پیشرفته',
          prepPercent: 40,
        ),
      ];

  static List<CampusEvent> events() => [
        CampusEvent(
          id: 1,
          title: 'کارگاه معماری تمیز در فلاتر',
          category: EventCategory.workshop,
          eventDate: _now.add(const Duration(days: 1, hours: 4)),
          location: 'سالن جابربن‌حیان',
          hasReminder: true,
          organizer: 'انجمن علمی کامپیوتر',
        ),
        CampusEvent(
          id: 2,
          title: 'سمینار هوش مصنوعی و سیستم‌های توزیع‌شده',
          category: EventCategory.seminar,
          eventDate: _now.add(const Duration(days: 3)),
          location: 'آمفی‌تئاتر مرکزی',
          hasReminder: false,
          organizer: 'دانشکده مهندسی کامپیوتر',
        ),
        CampusEvent(
          id: 3,
          title: 'جلسه هم‌اندیشی پروژه تیمی',
          category: EventCategory.personal,
          eventDate: _now,
          location: 'کتابخانه مرکزی - اتاق مطالعه ۲',
          hasReminder: true,
          organizer: 'گروه پروژه',
        ),
      ];

  static List<AppNotification> notifications() => const [
        AppNotification(
          id: 1,
          title: 'کلاس در ۱۵ دقیقه آینده',
          subtitle: 'ساختمان داده‌ها • کلاس ۱۰۲ مهندسی',
          timeLabel: '۱۵ دقیقه قبل',
          isUnread: true,
          type: 'class',
        ),
        AppNotification(
          id: 2,
          title: 'مهلت تحویل فردا ۲۳:۵۹',
          subtitle: 'تمرین ۳: درخت AVL • تمدیدشده تا ۲۵ آبان',
          timeLabel: '۱ روز مانده',
          isUnread: true,
          type: 'deadline',
        ),
        AppNotification(
          id: 3,
          title: 'یادآور آزمون میان‌ترم',
          subtitle: 'سیستم‌های عامل • تالار ۲',
          timeLabel: '۵ روز مانده',
          isUnread: false,
          type: 'exam',
        ),
        AppNotification(
          id: 4,
          title: 'پشتیبان‌گیری موفق',
          subtitle: 'فایل پشتیبان در حافظه دستگاه ذخیره شد',
          timeLabel: 'دیروز',
          isUnread: false,
          type: 'backup',
        ),
      ];
}
