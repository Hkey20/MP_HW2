import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/campus_providers.dart';

/// SCR_Sup_00_Splash + SCR_Sup_01_Onboarding_Step1 + SCR_Sup_02_Onboarding_Step2
class OnboardingFlowScreen extends ConsumerStatefulWidget {
  const OnboardingFlowScreen({super.key});

  @override
  ConsumerState<OnboardingFlowScreen> createState() =>
      _OnboardingFlowScreenState();
}

class _OnboardingFlowScreenState extends ConsumerState<OnboardingFlowScreen> {
  int _step = 0; // 0: Welcome, 1: Language & Theme

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(campusProvider);
    final notifier = ref.read(campusProvider.notifier);
    final scheme = Theme.of(context).colorScheme;

    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: _step == 0
              ? Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const Spacer(),
                    Center(
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(24),
                        child: Image.asset(
                          'assets/images/campuslife_logo.png',
                          width: 112,
                          height: 112,
                          errorBuilder: (_, __, ___) => Container(
                            width: 112,
                            height: 112,
                            decoration: BoxDecoration(
                              color: scheme.primary.withValues(alpha: 0.12),
                              borderRadius: BorderRadius.circular(24),
                            ),
                            child: Icon(
                              Icons.school_rounded,
                              size: 56,
                              color: scheme.primary,
                            ),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 28),
                    Text(
                      'خوش‌آمدگویی به کمپس‌لایف',
                      style: Theme.of(context).textTheme.headlineLarge,
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 12),
                    Text(
                      'مدیریت یکپارچه، مدرن و آفلاین زندگی دانشگاهی — کلاس‌ها، تکالیف، پروژه‌ها و امتحانات خود را بدون نیاز به اینترنت مدیریت کنید.',
                      style: Theme.of(context).textTheme.bodyMedium,
                      textAlign: TextAlign.center,
                    ),
                    const Spacer(),
                    FilledButton(
                      onPressed: () => setState(() => _step = 1),
                      child: const Text('شروع'),
                    ),
                    const SizedBox(height: 10),
                    TextButton(
                      onPressed: notifier.completeOnboarding,
                      child: const Text('ورود بدون تنظیمات'),
                    ),
                  ],
                )
              : Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const SizedBox(height: 24),
                    Text(
                      'زبان و پوسته',
                      style: Theme.of(context).textTheme.headlineLarge,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'زبان و ظاهر برنامه را انتخاب کنید.',
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                    const SizedBox(height: 28),
                    _OptionCard(
                      title: 'فارسی (پیشنهادی)',
                      subtitle: 'تقویم شمسی · راست‌چین RTL',
                      selected: state.locale.languageCode == 'fa',
                      onTap: () =>
                          notifier.setLocale(const Locale('fa', 'IR')),
                    ),
                    const SizedBox(height: 12),
                    _OptionCard(
                      title: 'English',
                      subtitle: 'Gregorian Calendar · LTR',
                      selected: state.locale.languageCode == 'en',
                      onTap: () =>
                          notifier.setLocale(const Locale('en', 'US')),
                    ),
                    const SizedBox(height: 28),
                    Text(
                      'پوسته برنامه:',
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    const SizedBox(height: 12),
                    SegmentedButton<ThemeMode>(
                      segments: const [
                        ButtonSegment(
                          value: ThemeMode.light,
                          label: Text('روشن'),
                          icon: Icon(Icons.light_mode_rounded),
                        ),
                        ButtonSegment(
                          value: ThemeMode.dark,
                          label: Text('تاریک'),
                          icon: Icon(Icons.dark_mode_rounded),
                        ),
                        ButtonSegment(
                          value: ThemeMode.system,
                          label: Text('سیستم'),
                          icon: Icon(Icons.settings_brightness_rounded),
                        ),
                      ],
                      selected: {state.themeMode},
                      onSelectionChanged: (s) => notifier.setThemeMode(s.first),
                    ),
                    const Spacer(),
                    FilledButton(
                      onPressed: notifier.completeOnboarding,
                      child: const Text('شروع استفاده'),
                    ),
                  ],
                ),
        ),
      ),
    );
  }
}

class _OptionCard extends StatelessWidget {
  const _OptionCard({
    required this.title,
    required this.subtitle,
    required this.selected,
    required this.onTap,
  });

  final String title;
  final String subtitle;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Card(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(
          color: selected ? scheme.primary : scheme.outlineVariant,
          width: selected ? 2 : 1,
        ),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title, style: Theme.of(context).textTheme.titleMedium),
                    const SizedBox(height: 4),
                    Text(subtitle,
                        style: Theme.of(context).textTheme.bodyMedium),
                  ],
                ),
              ),
              Icon(
                selected
                    ? Icons.check_circle_rounded
                    : Icons.radio_button_unchecked_rounded,
                color: selected ? scheme.primary : scheme.onSurfaceVariant,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
