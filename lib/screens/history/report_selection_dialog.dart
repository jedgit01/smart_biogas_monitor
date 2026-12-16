import 'package:material_ui/material_ui.dart';

import '../../theme/app_colors.dart';

enum SensorReportPeriod { daily, weekly, monthly }

class SensorReportSelection {
  final SensorReportPeriod period;
  final DateTime date;

  const SensorReportSelection({required this.period, required this.date});
}

Future<SensorReportSelection?> showReportSelectionDialog(BuildContext context) {
  return showDialog<SensorReportSelection>(
    context: context,
    builder: (dialogContext) {
      SensorReportPeriod? selectedPeriod;
      DateTime? selectedDate;
      final now = DateTime.now();
      var selectedMonth = now.month;
      var selectedYear = now.year;

      return StatefulBuilder(
        builder: (context, setDialogState) {
          Future<void> chooseDate() async {
            final picked = await showDatePicker(
              context: dialogContext,
              initialDate: selectedDate ?? now,
              firstDate: DateTime(2000),
              lastDate: now,
              builder: (context, child) => Theme(
                data: Theme.of(context).copyWith(
                  colorScheme: ColorScheme.light(
                    primary: AppColors.primary,
                    onPrimary: Colors.white,
                    surface: AppColors.surface,
                    onSurface: AppColors.textPrimary,
                  ),
                ),
                child: child!,
              ),
            );
            if (picked != null) {
              setDialogState(() => selectedDate = picked);
            }
          }

          final selection = _selectionFor(
            selectedPeriod,
            selectedDate,
            selectedMonth,
            selectedYear,
          );

          return AlertDialog(
            title: const Text('Select Report Type'),
            content: SingleChildScrollView(
              child: SizedBox(
                width: 420,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    for (final period in SensorReportPeriod.values)
                      _ReportTypeOption(
                        title: _periodTitle(period),
                        selected: selectedPeriod == period,
                        onTap: () => setDialogState(() {
                          selectedPeriod = period;
                          selectedDate = null;
                        }),
                      ),
                    if (selectedPeriod != null) ...[
                      const SizedBox(height: 12),
                      const Divider(),
                      const SizedBox(height: 8),
                      if (selectedPeriod == SensorReportPeriod.daily) ...[
                        Text(
                          'Select the day to include in the report.',
                          style: TextStyle(
                            color: AppColors.textSecondary,
                            fontSize: 13,
                          ),
                        ),
                        const SizedBox(height: 10),
                        _DateSelectionButton(
                          label: selectedDate == null
                              ? 'Choose date'
                              : _formatDate(selectedDate!),
                          onPressed: chooseDate,
                        ),
                      ] else if (selectedPeriod ==
                          SensorReportPeriod.weekly) ...[
                        Text(
                          'Choose any date in the week to report.',
                          style: TextStyle(
                            color: AppColors.textSecondary,
                            fontSize: 13,
                          ),
                        ),
                        const SizedBox(height: 10),
                        _DateSelectionButton(
                          label: selectedDate == null
                              ? 'Choose week'
                              : _weekLabel(selectedDate!),
                          onPressed: chooseDate,
                        ),
                      ] else ...[
                        Text(
                          'Select the month and year to report.',
                          style: TextStyle(
                            color: AppColors.textSecondary,
                            fontSize: 13,
                          ),
                        ),
                        const SizedBox(height: 10),
                        Row(
                          children: [
                            Expanded(
                              flex: 3,
                              child: DropdownButton<int>(
                                value: selectedMonth,
                                isExpanded: true,
                                underline: const SizedBox.shrink(),
                                items: List.generate(
                                  12,
                                  (index) => DropdownMenuItem(
                                    value: index + 1,
                                    child: Text(_monthName(index + 1)),
                                  ),
                                ),
                                onChanged: (month) {
                                  if (month != null) {
                                    setDialogState(() => selectedMonth = month);
                                  }
                                },
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              flex: 2,
                              child: DropdownButton<int>(
                                value: selectedYear,
                                isExpanded: true,
                                underline: const SizedBox.shrink(),
                                items: [
                                  for (
                                    var year = now.year;
                                    year >= 2000;
                                    year--
                                  )
                                    DropdownMenuItem(
                                      value: year,
                                      child: Text('$year'),
                                    ),
                                ],
                                onChanged: (year) {
                                  if (year != null) {
                                    setDialogState(() => selectedYear = year);
                                  }
                                },
                              ),
                            ),
                          ],
                        ),
                      ],
                    ],
                  ],
                ),
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(dialogContext),
                child: const Text('Cancel'),
              ),
              if (selection != null)
                FilledButton.icon(
                  onPressed: () => Navigator.pop(dialogContext, selection),
                  icon: const Icon(Icons.picture_as_pdf_rounded),
                  label: const Text('Generate PDF Report'),
                ),
            ],
          );
        },
      );
    },
  );
}

class _ReportTypeOption extends StatelessWidget {
  final String title;
  final bool selected;
  final VoidCallback onTap;

  const _ReportTypeOption({
    required this.title,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    AppColors.syncBrightness(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Material(
        color: selected ? AppColors.primaryLight : AppColors.surface,
        borderRadius: BorderRadius.circular(13),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(13),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(13),
              border: Border.all(
                color: selected ? AppColors.primary : AppColors.border,
              ),
            ),
            child: Row(
              children: [
                Icon(
                  selected
                      ? Icons.radio_button_checked_rounded
                      : Icons.radio_button_off_rounded,
                  color: selected ? AppColors.primary : AppColors.textSecondary,
                  size: 20,
                ),
                const SizedBox(width: 10),
                Text(
                  title,
                  style: TextStyle(
                    color: AppColors.textPrimary,
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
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

class _DateSelectionButton extends StatelessWidget {
  final String label;
  final VoidCallback onPressed;

  const _DateSelectionButton({required this.label, required this.onPressed});

  @override
  Widget build(BuildContext context) {
    AppColors.syncBrightness(context);
    return OutlinedButton.icon(
      onPressed: onPressed,
      icon: const Icon(Icons.calendar_month_rounded),
      label: Text(label),
      style: OutlinedButton.styleFrom(
        foregroundColor: AppColors.primary,
        side: BorderSide(color: AppColors.primary),
        alignment: Alignment.centerLeft,
      ),
    );
  }
}

SensorReportSelection? _selectionFor(
  SensorReportPeriod? period,
  DateTime? selectedDate,
  int month,
  int year,
) {
  if (period == SensorReportPeriod.monthly) {
    return SensorReportSelection(period: period!, date: DateTime(year, month));
  }
  if (period == null || selectedDate == null) return null;
  return SensorReportSelection(period: period, date: selectedDate);
}

String _periodTitle(SensorReportPeriod period) {
  switch (period) {
    case SensorReportPeriod.daily:
      return 'Daily Report';
    case SensorReportPeriod.weekly:
      return 'Weekly Report';
    case SensorReportPeriod.monthly:
      return 'Monthly Report';
  }
}

String _weekLabel(DateTime date) {
  final start = DateTime(date.year, date.month, date.day - date.weekday + 1);
  final end = start.add(const Duration(days: 6));
  return '${_formatDate(start)} – ${_formatDate(end)}';
}

String _formatDate(DateTime date) =>
    '${date.day.toString().padLeft(2, '0')}/'
    '${date.month.toString().padLeft(2, '0')}/${date.year}';

String _monthName(int month) => const [
  'January',
  'February',
  'March',
  'April',
  'May',
  'June',
  'July',
  'August',
  'September',
  'October',
  'November',
  'December',
][month - 1];
