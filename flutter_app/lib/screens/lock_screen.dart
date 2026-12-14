import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../core/utils/persian_utils.dart';
import '../providers/campus_providers.dart';

/// SCR_Sup_06_LockScreen
class LockScreen extends ConsumerStatefulWidget {
  const LockScreen({super.key});

  @override
  ConsumerState<LockScreen> createState() => _LockScreenState();
}

class _LockScreenState extends ConsumerState<LockScreen> {
  String _pin = '';
  bool _hasError = false;

  void _onDigit(String d) {
    if (_pin.length >= 4) return;
    setState(() {
      _hasError = false;
      _pin += d;
    });
    if (_pin.length == 4) {
      final expected = ref.read(campusProvider).profile.pinCode;
      if (_pin == expected) {
        ref.read(campusProvider.notifier).unlockWithPin(_pin);
      } else {
        setState(() {
          _hasError = true;
          _pin = '';
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final profile = ref.watch(campusProvider).profile;

    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            children: [
              const Spacer(),
              Icon(Icons.lock_outline_rounded, size: 44, color: scheme.primary),
              const SizedBox(height: 14),
              Text(
                'ورود به کمپس‌لایف',
                style: Theme.of(context).textTheme.headlineMedium,
              ),
              const SizedBox(height: 6),
              Text(
                _hasError
                    ? 'پین وارد شده نادرست است (پیش‌فرض: ۱۲۳۴)'
                    : 'پین ۴ رقمی را وارد کنید',
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: _hasError ? scheme.error : null,
                    ),
              ),
              const SizedBox(height: 24),
              Directionality(
                textDirection: TextDirection.ltr,
                child: Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: List.generate(4, (index) {
                        final filled = index < _pin.length;
                        return Container(
                          width: 16,
                          height: 16,
                          margin: const EdgeInsets.symmetric(horizontal: 10),
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: filled
                                ? scheme.primary
                                : scheme.surfaceContainerHigh,
                            border: Border.all(color: scheme.outlineVariant),
                          ),
                        );
                      }),
                    ),
                    const SizedBox(height: 36),
                    for (final row in [
                      ['1', '2', '3'],
                      ['4', '5', '6'],
                      ['7', '8', '9'],
                    ])
                      Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: row
                              .map((d) => _PinKey(
                                    label: PersianUtils.toPersianDigits(d),
                                    onTap: () => _onDigit(d),
                                  ))
                              .toList(),
                        ),
                      ),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        SizedBox(
                          width: 76,
                          height: 60,
                          child: profile.biometricEnabled
                              ? IconButton(
                                  tooltip: 'ورود با اثر انگشت',
                                  onPressed: () => ref
                                      .read(campusProvider.notifier)
                                      .unlockWithPin(profile.pinCode),
                                  icon: Icon(Icons.fingerprint_rounded,
                                      size: 30, color: scheme.primary),
                                )
                              : null,
                        ),
                        _PinKey(
                          label: PersianUtils.toPersianDigits('0'),
                          onTap: () => _onDigit('0'),
                        ),
                        SizedBox(
                          width: 76,
                          height: 60,
                          child: IconButton(
                            onPressed: () {
                              if (_pin.isNotEmpty) {
                                setState(() =>
                                    _pin = _pin.substring(0, _pin.length - 1));
                              }
                            },
                            icon: const Icon(Icons.backspace_outlined),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const Spacer(),
            ],
          ),
        ),
      ),
    );
  }
}

class _PinKey extends StatelessWidget {
  const _PinKey({required this.label, required this.onTap});

  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 10),
      child: Material(
        color: scheme.surfaceContainerHigh,
        borderRadius: BorderRadius.circular(18),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(18),
          child: SizedBox(
            width: 72,
            height: 60,
            child: Center(
              child: Text(
                label,
                style: Theme.of(context).textTheme.titleLarge,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
