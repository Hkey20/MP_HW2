import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../core/utils/persian_utils.dart';
import '../providers/campus_providers.dart';
import 'secondary_screens.dart';

/// SCR_06_Profile
class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(campusProvider);
    final notifier = ref.read(campusProvider.notifier);
    final scheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('پروفایل دانشجو'),
            Text(
              'حساب کاربری و تنظیمات',
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ],
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  CircleAvatar(
                    radius: 28,
                    backgroundColor: scheme.primary.withValues(alpha: 0.14),
                    child: Text(
                      state.profile.fullName.isNotEmpty
                          ? state.profile.fullName.substring(0, 1)
                          : 'ح',
                      style:
                          Theme.of(context).textTheme.headlineMedium?.copyWith(
                                color: scheme.primary,
                              ),
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(state.profile.fullName,
                            style: Theme.of(context).textTheme.titleLarge),
                        const SizedBox(height: 4),
                        Text(
                          '${state.profile.major} · معدل ${PersianUtils.toPersianDigits(state.profile.gpa.toStringAsFixed(2))}',
                          style: Theme.of(context).textTheme.bodyMedium,
                        ),
                        Text(
                          'شماره دانشجویی: ${PersianUtils.toPersianDigits(state.profile.studentId)}',
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),

          // Appearance
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('پوسته ظاهری',
                      style: Theme.of(context).textTheme.titleMedium),
                  const SizedBox(height: 12),
                  SizedBox(
                    width: double.infinity,
                    child: SegmentedButton<ThemeMode>(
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
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),

          // Management links
          Card(
            child: Column(
              children: [
                ListTile(
                  leading: Icon(Icons.layers_outlined, color: scheme.primary),
                  title: const Text('مدیریت نیم‌سال‌ها'),
                  subtitle: Text(state.activeSemester.title),
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => const SemesterManagementScreen(),
                      ),
                    );
                  },
                ),
                const Divider(height: 1),
                ListTile(
                  leading: Icon(Icons.translate_rounded, color: scheme.primary),
                  title: const Text('زبان و تقویم'),
                  subtitle: Text(state.locale.languageCode == 'fa'
                      ? 'فارسی · تقویم شمسی'
                      : 'English · Gregorian'),
                  trailing: Switch(
                    value: state.locale.languageCode == 'fa',
                    onChanged: (isFa) => notifier.setLocale(
                      isFa
                          ? const Locale('fa', 'IR')
                          : const Locale('en', 'US'),
                    ),
                  ),
                ),
                const Divider(height: 1),
                ListTile(
                  leading: Icon(Icons.storage_rounded, color: scheme.primary),
                  title: const Text('پشتیبان و بازیابی'),
                  subtitle: const Text('خروجی و بازیابی فایل JSON'),
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => const DataManagementScreen(),
                      ),
                    );
                  },
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),

          // Security
          Card(
            child: Column(
              children: [
                SwitchListTile(
                  secondary: Icon(Icons.pin_outlined, color: scheme.primary),
                  title: const Text('ورود با پین'),
                  subtitle: const Text('قفل ۴ رقمی هنگام ورود'),
                  value: state.profile.pinEnabled,
                  onChanged: notifier.togglePinLock,
                ),
                const Divider(height: 1),
                SwitchListTile(
                  secondary:
                      Icon(Icons.fingerprint_rounded, color: scheme.primary),
                  title: const Text('ورود با اثر انگشت'),
                  value: state.profile.biometricEnabled,
                  onChanged: notifier.toggleBiometric,
                ),
                if (state.profile.pinEnabled) ...[
                  const Divider(height: 1),
                  ListTile(
                    leading: Icon(Icons.lock_rounded, color: scheme.primary),
                    title: const Text('قفل فوری برنامه'),
                    onTap: notifier.lockApp,
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}
