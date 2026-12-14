import 'package:flutter/material.dart';
import '../core/theme/app_colors.dart';

/// SCR_Sup_05_EndSemesterConfirmModal
class EndSemesterConfirmDialog extends StatefulWidget {
  const EndSemesterConfirmDialog({
    super.key,
    required this.currentSemesterTitle,
    required this.onConfirm,
  });

  final String currentSemesterTitle;
  final void Function(String nextSemesterTitle) onConfirm;

  @override
  State<EndSemesterConfirmDialog> createState() =>
      _EndSemesterConfirmDialogState();
}

class _EndSemesterConfirmDialogState extends State<EndSemesterConfirmDialog> {
  final _titleController =
      TextEditingController(text: 'نیم‌سال دوم ۱۴۰۵-۱۴۰۶');

  @override
  void dispose() {
    _titleController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final warningColor =
        isDark ? AppColors.extendedDark : AppColors.extendedLight;

    return AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      icon: Icon(Icons.archive_rounded, color: warningColor, size: 32),
      title: const Text('اتمام نیم‌سال جاری؟'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            'دروس و نمرات «${widget.currentSemesterTitle}» در حافظه دستگاه آرشیو شده و ترم جدید آغاز می‌شود.',
            style: Theme.of(context).textTheme.bodyMedium,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 14),
          TextField(
            controller: _titleController,
            decoration: const InputDecoration(
              labelText: 'عنوان نیم‌سال جدید',
            ),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('انصراف'),
        ),
        FilledButton(
          onPressed: () {
            final nextTitle = _titleController.text.trim();
            if (nextTitle.isNotEmpty) {
              widget.onConfirm(nextTitle);
              Navigator.of(context).pop();
            }
          },
          child: const Text('آرشیو و شروع'),
        ),
      ],
    );
  }
}
