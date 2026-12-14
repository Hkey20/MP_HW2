import 'package:flutter/material.dart';
import 'package:shamsi_date/shamsi_date.dart';
import '../core/utils/persian_utils.dart';

/// Opens a native-looking Jalali (Persian) date picker when the active locale
/// is `fa`, or falls back to Material's Gregorian `showDatePicker` in `en`.
Future<DateTime?> showCampusDatePicker({
  required BuildContext context,
  required DateTime initialDate,
  DateTime? firstDate,
  DateTime? lastDate,
}) {
  final first = firstDate ?? DateTime.now().subtract(const Duration(days: 365));
  final last = lastDate ?? DateTime.now().add(const Duration(days: 730));
  final clampedInitial = initialDate.isBefore(first)
      ? first
      : (initialDate.isAfter(last) ? last : initialDate);

  final localeCode = Localizations.localeOf(context).languageCode;
  if (localeCode != 'fa') {
    return showDatePicker(
      context: context,
      initialDate: clampedInitial,
      firstDate: first,
      lastDate: last,
    );
  }

  return showDialog<DateTime>(
    context: context,
    builder: (ctx) => _JalaliDatePickerDialog(
      initialDate: clampedInitial,
      firstDate: first,
      lastDate: last,
    ),
  );
}

class _JalaliDatePickerDialog extends StatefulWidget {
  const _JalaliDatePickerDialog({
    required this.initialDate,
    required this.firstDate,
    required this.lastDate,
  });

  final DateTime initialDate;
  final DateTime firstDate;
  final DateTime lastDate;

  @override
  State<_JalaliDatePickerDialog> createState() =>
      _JalaliDatePickerDialogState();
}

class _JalaliDatePickerDialogState extends State<_JalaliDatePickerDialog> {
  late Jalali _selected;
  late int _viewYear;
  late int _viewMonth;

  DateTime _dateOnly(DateTime dt) => DateTime(dt.year, dt.month, dt.day);

  bool _isInRange(Jalali j) {
    final dt = _dateOnly(j.toDateTime());
    final minDt = _dateOnly(widget.firstDate);
    final maxDt = _dateOnly(widget.lastDate);
    return !dt.isBefore(minDt) && !dt.isAfter(maxDt);
  }

  @override
  void initState() {
    super.initState();
    _selected = Jalali.fromDateTime(widget.initialDate);
    _viewYear = _selected.year;
    _viewMonth = _selected.month;
  }

  void _shiftMonth(int delta) {
    final totalMonths = _viewYear * 12 + (_viewMonth - 1) + delta;
    setState(() {
      _viewYear = totalMonths ~/ 12;
      _viewMonth = (totalMonths % 12) + 1;
    });
  }

  void _jumpToToday() {
    final today = Jalali.now();
    if (!_isInRange(today)) return;
    setState(() {
      _selected = today;
      _viewYear = today.year;
      _viewMonth = today.month;
    });
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final isRtl = Directionality.of(context) == TextDirection.rtl;
    final today = Jalali.now();
    final monthLen = Jalali(_viewYear, _viewMonth, 1).monthLength;
    final firstOffset = Jalali(_viewYear, _viewMonth, 1).weekDay - 1;
    final totalSlots = firstOffset + monthLen;
    final rowCount = (totalSlots / 7).ceil();
    final firstYear = Jalali.fromDateTime(widget.firstDate).year;
    final lastYear = Jalali.fromDateTime(widget.lastDate).year;

    return Dialog(
      insetPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 360),
        child: Padding(
          padding: const EdgeInsets.all(18),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'انتخاب تاریخ (شمسی)',
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                      const SizedBox(height: 2),
                      Text(
                        PersianUtils.formatJalaliDate(_selected.toDateTime()),
                        style:
                            Theme.of(context).textTheme.titleMedium?.copyWith(
                                  color: scheme.primary,
                                  fontWeight: FontWeight.w700,
                                ),
                      ),
                    ],
                  ),
                  if (_isInRange(today))
                    TextButton(
                      onPressed: _jumpToToday,
                      child: const Text('امروز'),
                    ),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  IconButton(
                    tooltip: 'ماه قبل',
                    onPressed: () => _shiftMonth(-1),
                    icon: Directionality(
                      textDirection: TextDirection.ltr,
                      child: Icon(
                        isRtl
                            ? Icons.chevron_right_rounded
                            : Icons.chevron_left_rounded,
                      ),
                    ),
                  ),
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        PersianUtils.jalaliMonths[_viewMonth - 1],
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      const SizedBox(width: 8),
                      DropdownButton<int>(
                        value: _viewYear.clamp(firstYear, lastYear),
                        underline: const SizedBox.shrink(),
                        isDense: true,
                        items: [
                          for (var y = firstYear; y <= lastYear; y++)
                            DropdownMenuItem(
                              value: y,
                              child: Text(PersianUtils.toPersianDigits(y)),
                            ),
                        ],
                        onChanged: (y) {
                          if (y != null) setState(() => _viewYear = y);
                        },
                      ),
                    ],
                  ),
                  IconButton(
                    tooltip: 'ماه بعد',
                    onPressed: () => _shiftMonth(1),
                    icon: Directionality(
                      textDirection: TextDirection.ltr,
                      child: Icon(
                        isRtl
                            ? Icons.chevron_left_rounded
                            : Icons.chevron_right_rounded,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Row(
                children: PersianUtils.shortWeekDays
                    .map(
                      (d) => Expanded(
                        child: Text(
                          d,
                          textAlign: TextAlign.center,
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                      ),
                    )
                    .toList(),
              ),
              const SizedBox(height: 8),
              for (var row = 0; row < rowCount; row++)
                Padding(
                  padding: const EdgeInsets.only(bottom: 4),
                  child: Row(
                    children: [
                      for (var col = 0; col < 7; col++)
                        Expanded(
                          child: Builder(
                            builder: (context) {
                              final cellIndex = row * 7 + col;
                              final day = cellIndex - firstOffset + 1;
                              if (day < 1 || day > monthLen) {
                                return const SizedBox(height: 38);
                              }
                              final candidate =
                                  Jalali(_viewYear, _viewMonth, day);
                              final enabled = _isInRange(candidate);
                              final isSelected = _selected.year == _viewYear &&
                                  _selected.month == _viewMonth &&
                                  _selected.day == day;
                              final isToday = today.year == _viewYear &&
                                  today.month == _viewMonth &&
                                  today.day == day;

                              return Padding(
                                padding: const EdgeInsets.all(2),
                                child: InkWell(
                                  onTap: enabled
                                      ? () =>
                                          setState(() => _selected = candidate)
                                      : null,
                                  borderRadius: BorderRadius.circular(10),
                                  child: Container(
                                    height: 36,
                                    alignment: Alignment.center,
                                    decoration: BoxDecoration(
                                      color: isSelected
                                          ? scheme.primary
                                          : Colors.transparent,
                                      borderRadius: BorderRadius.circular(10),
                                      border: isToday && !isSelected
                                          ? Border.all(
                                              color: scheme.primary,
                                              width: 1.4,
                                            )
                                          : null,
                                    ),
                                    child: Text(
                                      PersianUtils.toPersianDigits(day),
                                      style: TextStyle(
                                        fontSize: 13,
                                        color: !enabled
                                            ? scheme.onSurface
                                                .withValues(alpha: 0.3)
                                            : isSelected
                                                ? scheme.onPrimary
                                                : scheme.onSurface,
                                        fontWeight: isSelected || isToday
                                            ? FontWeight.w700
                                            : FontWeight.w400,
                                      ),
                                    ),
                                  ),
                                ),
                              );
                            },
                          ),
                        ),
                    ],
                  ),
                ),
              const SizedBox(height: 12),
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  TextButton(
                    onPressed: () => Navigator.of(context).pop(),
                    child: const Text('انصراف'),
                  ),
                  const SizedBox(width: 8),
                  FilledButton(
                    onPressed: () =>
                        Navigator.of(context).pop(_selected.toDateTime()),
                    child: const Text('تأیید'),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
