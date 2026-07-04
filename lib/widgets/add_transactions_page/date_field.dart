import 'package:flutter/material.dart';
import '../../theme/app_colors.dart';

class DateField extends StatelessWidget {
  final DateTime selectedDate;
  final Function(DateTime) onSelect;

  const DateField({
    super.key,
    required this.selectedDate,
    required this.onSelect,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: GestureDetector(
        onTap: () => _openPicker(context),
        child: Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: context.colors.surface,
            borderRadius: BorderRadius.circular(AppColors.radiusM),
            border: Border.all(color: context.colors.cardBorder),
          ),
          child: Row(
            children: [
              Icon(Icons.calendar_today_rounded,
                  size: 20, color: context.colors.gold),
              const SizedBox(width: 12),
              Text(
                "Tarih",
                style: TextStyle(color: context.colors.textSecondary),
              ),
              const Spacer(),
              Text(
                _formatDate(selectedDate),
                style: const TextStyle(fontWeight: FontWeight.w600),
              ),
              const SizedBox(width: 6),
              const Icon(Icons.keyboard_arrow_down),
            ],
          ),
        ),
      ),
    );
  }

  void _openPicker(BuildContext context) {
    DateTime tempDate = selectedDate;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) {
        return StatefulBuilder(
          builder: (context, setStateModal) {
            return Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: context.colors.surface,
                borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(30),
                ),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // 🔥 HANDLE
                  Container(
                    width: 40,
                    height: 4,
                    margin: const EdgeInsets.only(bottom: 16),
                    decoration: BoxDecoration(
                      color: context.colors.cardBorder,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),

                  // 🔥 HEADER
                  const Text(
                    "Tarih Seç",
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
                  ),

                  const SizedBox(height: 16),

                  // 🔥 QUICK ACTIONS
                  Row(
                    children: [
                      _quickButton(
                        context,
                        "Bugün",
                        DateTime.now(),
                        setStateModal,
                      ),
                      _quickButton(
                        context,
                        "Dün",
                        DateTime.now().subtract(const Duration(days: 1)),
                        setStateModal,
                      ),
                    ],
                  ),

                  const SizedBox(height: 16),

                  // 🔥 CALENDAR
                  Theme(
                    data: Theme.of(context).copyWith(
                      colorScheme: Theme.of(context).colorScheme.copyWith(
                        primary: context.colors.accent,
                        onPrimary: context.colors.onAccent,
                      ),
                    ),
                    child: CalendarDatePicker(
                      initialDate: selectedDate,
                      firstDate: DateTime(2020),
                      lastDate: DateTime(2100),
                      onDateChanged: (date) {
                        setStateModal(() => tempDate = date);
                      },
                    ),
                  ),

                  const SizedBox(height: 16),

                  // 🔥 SAVE BUTTON
                  SizedBox(
                    width: double.infinity,
                    height: 55,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: context.colors.accent,
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(AppColors.radiusL),
                        ),
                      ),
                      onPressed: () {
                        onSelect(tempDate);
                        Navigator.pop(context);
                      },
                      child: Text(
                        "Seç",
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                          color: context.colors.onAccent,
                        ),
                      ),
                    ),
                  ),

                  const SizedBox(height: 10),
                ],
              ),
            );
          },
        );
      },
    );
  }

  // 🔥 QUICK BUTTON
  Widget _quickButton(
    BuildContext context,
    String title,
    DateTime date,
    Function setStateModal,
  ) {
    return Expanded(
      child: GestureDetector(
        onTap: () {
          setStateModal(() {
            // sadece tempDate değiştiriyoruz
          });
        },
        child: Container(
          margin: const EdgeInsets.symmetric(horizontal: 4),
          padding: const EdgeInsets.symmetric(vertical: 10),
          decoration: BoxDecoration(
            color: context.colors.surfaceVariant,
            borderRadius: BorderRadius.circular(14),
          ),
          child: Center(
            child: Text(
              title,
              style: const TextStyle(fontWeight: FontWeight.w500),
            ),
          ),
        ),
      ),
    );
  }

  String _formatDate(DateTime d) {
    return "${d.day}/${d.month}/${d.year}";
  }
}
