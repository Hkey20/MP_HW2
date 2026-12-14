import 'package:flutter/material.dart';
import '../core/utils/persian_utils.dart';
import '../data/models/campus_models.dart';

/// SCR_Sup_04_ExtendDeadlineSheet
class ExtendDeadlineSheet extends StatefulWidget {
  const ExtendDeadlineSheet({
    super.key,
    required this.assignment,
    required this.onConfirm,
  });

  final Assignment assignment;
  final void Function(DateTime newDeadline, String reason) onConfirm;

  @override
  State<ExtendDeadlineSheet> createState() => _ExtendDeadlineSheetState();
}

class _ExtendDeadlineSheetState extends State<ExtendDeadlineSheet> {
  late DateTime _selectedDeadline;
  late TextEditingController _reasonController;

  @override
  void initState() {
    super.initState();
    _selectedDeadline =
        widget.assignment.effectiveDeadline.add(const Duration(days: 3));
    _reasonController = TextEditingController(
      text: widget.assignment.extensionReason ??
          'هماهنگی با استاد جهت تکمیل پیاده‌سازی',
    );
  }

  @override
  void dispose() {
    _reasonController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Padding(
      padding: EdgeInsets.only(
        left: 20,
        right: 20,
        top: 12,
        bottom: MediaQuery.of(context).viewInsets.bottom + 24,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Center(
            child: Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: scheme.outlineVariant,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
          const SizedBox(height: 16),
          Text(
            'تمدید مهلت تحویل',
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: 4),
          Text(
            widget.assignment.title,
            style: Theme.of(context).textTheme.bodyMedium,
          ),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: scheme.surfaceContainerHigh,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'مهلت اولیه: ${PersianUtils.formatJalaliDate(widget.assignment.originalDeadline, includeWeekday: false)}',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
                const SizedBox(height: 6),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'مهلت جدید: ${PersianUtils.formatJalaliDate(_selectedDeadline, includeWeekday: false)}',
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            color: scheme.primary,
                          ),
                    ),
                    Row(
                      children: [
                        IconButton(
                          tooltip: 'کاهش یک روز',
                          onPressed: () {
                            setState(() {
                              _selectedDeadline = _selectedDeadline
                                  .subtract(const Duration(days: 1));
                            });
                          },
                          icon: const Icon(Icons.remove_circle_outline_rounded),
                        ),
                        IconButton(
                          tooltip: 'افزایش یک روز',
                          onPressed: () {
                            setState(() {
                              _selectedDeadline =
                                  _selectedDeadline.add(const Duration(days: 1));
                            });
                          },
                          icon: const Icon(Icons.add_circle_outline_rounded),
                        ),
                      ],
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          TextField(
            controller: _reasonController,
            maxLines: 2,
            decoration: const InputDecoration(
              labelText: 'توضیحات تمدید',
              hintText: 'دلیل تمدید مهلت را بنویسید...',
            ),
          ),
          const SizedBox(height: 18),
          FilledButton(
            onPressed: () {
              widget.onConfirm(_selectedDeadline, _reasonController.text.trim());
              Navigator.of(context).pop();
            },
            child: const Text('ثبت تمدید'),
          ),
        ],
      ),
    );
  }
}
