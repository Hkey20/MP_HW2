import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:local_auth/local_auth.dart';
import '../core/utils/persian_utils.dart';
import '../providers/campus_providers.dart';
import 'secondary_screens.dart';

enum _PinSheetMode { enable, change, disable }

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
                  subtitle: Text(
                    state.profile.pinEnabled
                        ? 'فعال · هنگام ورود و بازگشت رمز می‌خواهد'
                        : 'قفل ۴ رقمی هنگام بازگشت به برنامه',
                  ),
                  value: state.profile.pinEnabled,
                  onChanged: (enabled) {
                    _showPinSheet(
                      context,
                      ref,
                      mode: enabled
                          ? _PinSheetMode.enable
                          : _PinSheetMode.disable,
                    );
                  },
                ),
                if (state.profile.pinEnabled) ...[
                  const Divider(height: 1),
                  ListTile(
                    leading:
                        Icon(Icons.password_rounded, color: scheme.primary),
                    title: const Text('تغییر رمز پین'),
                    subtitle: const Text('تنظیم رمز ۴ رقمی جدید'),
                    trailing: const Icon(Icons.chevron_right_rounded),
                    onTap: () => _showPinSheet(
                      context,
                      ref,
                      mode: _PinSheetMode.change,
                    ),
                  ),
                  const Divider(height: 1),
                  SwitchListTile(
                    secondary:
                        Icon(Icons.fingerprint_rounded, color: scheme.primary),
                    title: const Text('ورود با اثر انگشت / چهره'),
                    subtitle: const Text('نیازمند تأیید بیومتریک واقعی دستگاه'),
                    value: state.profile.biometricEnabled,
                    onChanged: (enabled) =>
                        _handleBiometricToggle(context, ref, enabled),
                  ),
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

  Future<void> _handleBiometricToggle(
    BuildContext context,
    WidgetRef ref,
    bool enabled,
  ) async {
    final notifier = ref.read(campusProvider.notifier);
    if (!enabled) {
      notifier.toggleBiometric(false);
      return;
    }

    if (kIsWeb) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'ورود با بیومتریک فقط در نسخه موبایل و دسکتاپ (ویندوز/اندروید) در دسترس است.',
          ),
        ),
      );
      return;
    }

    final auth = LocalAuthentication();
    notifier.setBiometricAuthInProgress(true);
    try {
      final supported = await auth.isDeviceSupported();
      final canCheck = await auth.canCheckBiometrics;
      if (!supported && !canCheck) {
        if (!context.mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
                'سنسور بیومتریک روی این دستگاه پشتیبانی یا تنظیم نشده است.'),
          ),
        );
        return;
      }

      final verified = await auth.authenticate(
        localizedReason: 'برای فعال‌سازی ورود بیومتریک، هویت خود را تأیید کنید',
        biometricOnly: defaultTargetPlatform != TargetPlatform.windows,
        persistAcrossBackgrounding: true,
      );

      if (!context.mounted) return;
      if (verified) {
        notifier.toggleBiometric(true);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('ورود با بیومتریک با موفقیت فعال شد.')),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('تأیید بیومتریک لغو یا ناموفق بود.')),
        );
      }
    } on LocalAuthException catch (_) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('دسترسی به سنسور بیومتریک امکان‌پذیر نشد.'),
        ),
      );
    } on PlatformException catch (_) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('دسترسی به سنسور بیومتریک امکان‌پذیر نشد.'),
        ),
      );
    } finally {
      notifier.setBiometricAuthInProgress(false);
    }
  }

  void _showPinSheet(
    BuildContext context,
    WidgetRef ref, {
    required _PinSheetMode mode,
  }) {
    final currentCtrl = TextEditingController();
    final newCtrl = TextEditingController();
    final confirmCtrl = TextEditingController();
    String? errorText;

    final title = switch (mode) {
      _PinSheetMode.enable => 'تنظیم رمز پین ۴ رقمی',
      _PinSheetMode.change => 'تغییر رمز پین',
      _PinSheetMode.disable => 'غیرفعال‌سازی قفل پین',
    };

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setModalState) => SafeArea(
          child: SingleChildScrollView(
            padding: EdgeInsets.only(
              left: 20,
              right: 20,
              top: 20,
              bottom: MediaQuery.of(ctx).viewInsets.bottom + 24,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(title, style: Theme.of(context).textTheme.titleLarge),
                const SizedBox(height: 12),
                if (mode != _PinSheetMode.enable) ...[
                  Directionality(
                    textDirection: TextDirection.ltr,
                    child: TextField(
                      controller: currentCtrl,
                      keyboardType: TextInputType.number,
                      obscureText: true,
                      maxLength: 4,
                      inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                      decoration: const InputDecoration(
                        labelText: 'پین فعلی (۴ رقم)',
                        counterText: '',
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),
                ],
                if (mode != _PinSheetMode.disable) ...[
                  Directionality(
                    textDirection: TextDirection.ltr,
                    child: TextField(
                      controller: newCtrl,
                      keyboardType: TextInputType.number,
                      obscureText: true,
                      maxLength: 4,
                      inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                      decoration: const InputDecoration(
                        labelText: 'پین جدید (۴ رقم)',
                        counterText: '',
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),
                  Directionality(
                    textDirection: TextDirection.ltr,
                    child: TextField(
                      controller: confirmCtrl,
                      keyboardType: TextInputType.number,
                      obscureText: true,
                      maxLength: 4,
                      inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                      decoration: const InputDecoration(
                        labelText: 'تکرار پین جدید',
                        counterText: '',
                      ),
                    ),
                  ),
                ],
                if (errorText != null) ...[
                  const SizedBox(height: 10),
                  Text(
                    errorText!,
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: Theme.of(context).colorScheme.error,
                        ),
                  ),
                ],
                const SizedBox(height: 16),
                FilledButton(
                  onPressed: () {
                    final expected = ref.read(campusProvider).profile.pinCode;
                    final notifier = ref.read(campusProvider.notifier);

                    if (mode != _PinSheetMode.enable &&
                        currentCtrl.text != expected) {
                      setModalState(
                          () => errorText = 'پین فعلی وارد شده نادرست است.');
                      return;
                    }

                    if (mode == _PinSheetMode.disable) {
                      notifier.disablePinLock();
                      Navigator.of(ctx).pop();
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('قفل پین غیرفعال شد.')),
                      );
                      return;
                    }

                    final next = newCtrl.text.trim();
                    if (next.length != 4) {
                      setModalState(
                          () => errorText = 'پین باید دقیقاً ۴ رقم باشد.');
                      return;
                    }
                    if (next != confirmCtrl.text.trim()) {
                      setModalState(() =>
                          errorText = 'تکرار پین با پین جدید یکسان نیست.');
                      return;
                    }

                    if (mode == _PinSheetMode.enable) {
                      notifier.enablePinLock(next);
                      Navigator.of(ctx).pop();
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('قفل پین ۴ رقمی فعال شد.'),
                        ),
                      );
                    } else {
                      notifier.changePin(next);
                      Navigator.of(ctx).pop();
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('رمز پین با موفقیت تغییر یافت.'),
                        ),
                      );
                    }
                  },
                  child: Text(
                    mode == _PinSheetMode.disable
                        ? 'تأیید و غیرفعال‌سازی'
                        : 'ذخیره رمز پین',
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
