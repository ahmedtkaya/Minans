import 'package:flutter/material.dart';
import '../../theme/app_colors.dart';

/// Seçilen tarih aralığını bildirir. `start`/`end` null ise sınır yok demektir.
typedef DateRangeChanged = void Function(DateTime? start, DateTime? end);

enum _RangePreset { all, today, last7, last30, thisMonth, thisYear, custom }

class DateRangeDropdown extends StatefulWidget {
  final DateRangeChanged onChanged;
  const DateRangeDropdown({super.key, required this.onChanged});

  @override
  State<DateRangeDropdown> createState() => _DateRangeDropdownState();
}

class _DateRangeDropdownState extends State<DateRangeDropdown> {
  String _label = 'Tüm Zamanlar';

  static const _presetLabels = {
    _RangePreset.all: 'Tüm Zamanlar',
    _RangePreset.today: 'Bugün',
    _RangePreset.last7: 'Son 7 Gün',
    _RangePreset.last30: 'Son 30 Gün',
    _RangePreset.thisMonth: 'Bu Ay',
    _RangePreset.thisYear: 'Bu Yıl',
    _RangePreset.custom: 'Özel Aralık…',
  };

  Future<void> _onSelected(_RangePreset preset) async {
    final now = DateTime.now();
    DateTime? start;
    DateTime? end;

    switch (preset) {
      case _RangePreset.all:
        start = null;
        end = null;
      case _RangePreset.today:
        start = DateTime(now.year, now.month, now.day);
        end = now;
      case _RangePreset.last7:
        start = now.subtract(const Duration(days: 7));
        end = now;
      case _RangePreset.last30:
        start = now.subtract(const Duration(days: 30));
        end = now;
      case _RangePreset.thisMonth:
        start = DateTime(now.year, now.month, 1);
        end = now;
      case _RangePreset.thisYear:
        start = DateTime(now.year, 1, 1);
        end = now;
      case _RangePreset.custom:
        final picked = await showDateRangePicker(
          context: context,
          firstDate: DateTime(2015),
          lastDate: DateTime(now.year + 1, 12, 31),
          helpText: 'Tarih Aralığı Seç',
          saveText: 'Tamam',
          builder: (context, child) => Theme(
            data: Theme.of(context).copyWith(
              colorScheme: Theme.of(
                context,
              ).colorScheme.copyWith(primary: context.colors.accent),
            ),
            child: child!,
          ),
        );
        if (picked == null) return;
        start = DateTime(
          picked.start.year,
          picked.start.month,
          picked.start.day,
        );
        end = DateTime(
          picked.end.year,
          picked.end.month,
          picked.end.day,
          23,
          59,
          59,
        );
    }

    setState(() {
      _label = preset == _RangePreset.custom
          ? '${_fmtDate(start!)} - ${_fmtDate(end!)}'
          : _presetLabels[preset]!;
    });
    widget.onChanged(start, end);
  }

  @override
  Widget build(BuildContext context) {
    return PopupMenuButton<_RangePreset>(
      onSelected: _onSelected,
      offset: const Offset(0, 44),
      color: context.colors.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
      ),
      itemBuilder: (context) => _RangePreset.values
          .map(
            (p) => PopupMenuItem<_RangePreset>(
              value: p,
              child: Text(
                _presetLabels[p]!,
                style: const TextStyle(fontSize: 14),
              ),
            ),
          )
          .toList(),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        decoration: BoxDecoration(
          color: context.colors.surface,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: Theme.of(context).colorScheme.outline.withValues(alpha: 0.15),
            width: 0.5,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.date_range_rounded,
              size: 18,
              color: context.colors.accent,
            ),
            const SizedBox(width: 8),
            Text(
              _label,
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w500,
              ),
            ),
            const SizedBox(width: 4),
            Icon(
              Icons.keyboard_arrow_down_rounded,
              size: 20,
              color: context.colors.textSecondary,
            ),
          ],
        ),
      ),
    );
  }

  String _fmtDate(DateTime d) => '${d.day}/${d.month}/${d.year}';
}
