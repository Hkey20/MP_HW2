import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'core/theme/app_theme.dart';
import 'providers/campus_providers.dart';
import 'screens/calendar_screen.dart';
import 'screens/courses_list_screen.dart';
import 'screens/dashboard_screen.dart';
import 'screens/lock_screen.dart';
import 'screens/profile_screen.dart';
import 'screens/splash_onboarding_screens.dart';
import 'screens/timetable_screen.dart';

class CampusLifeApp extends ConsumerStatefulWidget {
  const CampusLifeApp({super.key});

  @override
  ConsumerState<CampusLifeApp> createState() => _CampusLifeAppState();
}

class _CampusLifeAppState extends ConsumerState<CampusLifeApp>
    with WidgetsBindingObserver {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState lifecycleState) {
    if (lifecycleState == AppLifecycleState.paused ||
        lifecycleState == AppLifecycleState.hidden) {
      final current = ref.read(campusProvider);
      if (current.hasCompletedOnboarding &&
          current.profile.pinEnabled &&
          !current.isAuthenticatingBiometric &&
          current.isUnlocked) {
        ref.read(campusProvider.notifier).lockApp();
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(campusProvider);
    final isRtl = state.locale.languageCode == 'fa';

    return MaterialApp(
      title: 'CampusLife',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light(),
      darkTheme: AppTheme.dark(),
      themeMode: state.themeMode,
      locale: state.locale,
      supportedLocales: const [
        Locale('fa', 'IR'),
        Locale('en', 'US'),
      ],
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      builder: (context, child) {
        return Directionality(
          textDirection: isRtl ? TextDirection.rtl : TextDirection.ltr,
          child: child ?? const SizedBox.shrink(),
        );
      },
      home: !state.hasCompletedOnboarding
          ? const OnboardingFlowScreen()
          : (state.profile.pinEnabled && !state.isUnlocked)
              ? const LockScreen()
              : const CampusMainShell(),
    );
  }
}

class CampusMainShell extends StatefulWidget {
  const CampusMainShell({super.key});

  @override
  State<CampusMainShell> createState() => _CampusMainShellState();
}

class _CampusMainShellState extends State<CampusMainShell> {
  int _currentIndex = 0;

  @override
  Widget build(BuildContext context) {
    final pages = [
      DashboardScreen(
        onNavigateTab: (index) => setState(() => _currentIndex = index),
      ),
      const TimetableScreen(),
      const CoursesListScreen(),
      const CalendarScreen(),
      const ProfileScreen(),
    ];

    return Scaffold(
      body: IndexedStack(
        index: _currentIndex,
        children: pages,
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _currentIndex,
        onDestinationSelected: (idx) => setState(() => _currentIndex = idx),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home_rounded),
            label: 'خانه',
          ),
          NavigationDestination(
            icon: Icon(Icons.schedule_outlined),
            selectedIcon: Icon(Icons.schedule_rounded),
            label: 'برنامه',
          ),
          NavigationDestination(
            icon: Icon(Icons.menu_book_outlined),
            selectedIcon: Icon(Icons.menu_book_rounded),
            label: 'دروس',
          ),
          NavigationDestination(
            icon: Icon(Icons.calendar_month_outlined),
            selectedIcon: Icon(Icons.calendar_month_rounded),
            label: 'تقویم',
          ),
          NavigationDestination(
            icon: Icon(Icons.person_outline_rounded),
            selectedIcon: Icon(Icons.person_rounded),
            label: 'پروفایل',
          ),
        ],
      ),
    );
  }
}
