import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../theme/app_colors.dart';
import '../../utils/dates.dart';
import '../common/app_ui.dart';

/// Alım gücü kartının kurulum durumu: açılış bakiyesi girilmemiş
/// (report 400 `OPENING_BALANCE_REQUIRED`). Tek alan + tarih + kaydet.
class OpeningBalancePrompt extends StatelessWidget {
  final Future<void> Function(double amount, DateTime date) onSubmit;

  const OpeningBalancePrompt({super.key, required this.onSubmit});

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return AppCard(
      radius: AppColors.radiusL,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'ALIM GÜCÜ KARNESİ',
            style: TextStyle(
              fontSize: 11.5,
              fontWeight: FontWeight.w700,
              letterSpacing: 1,
              color: c.textTertiary,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Net değerini TL, dolar ve gram altın cinsinden takip et. '
            'Başlamak için takibin başlayacağı tarihteki nakit bakiyeni gir.',
            style: TextStyle(
              fontSize: 13,
              height: 1.45,
              color: c.textSecondary,
            ),
          ),
          const SizedBox(height: 14),
          OpeningBalanceForm(onSubmit: onSubmit),
        ],
      ),
    );
  }
}

/// Açılış bakiyesi formu — hem Raporlar'daki kurulum kartında hem de
/// Profil'deki düzenleme diyaloğunda kullanılır. Hataları kendi içinde
/// gösterir; başarılıysa [onSubmit] sonrası üst widget durumu değiştirir.
class OpeningBalanceForm extends StatefulWidget {
  final Future<void> Function(double amount, DateTime date) onSubmit;
  final String submitLabel;

  const OpeningBalanceForm({
    super.key,
    required this.onSubmit,
    this.submitLabel = 'Kaydet ve Başla',
  });

  @override
  State<OpeningBalanceForm> createState() => _OpeningBalanceFormState();
}

class _OpeningBalanceFormState extends State<OpeningBalanceForm> {
  final _amountController = TextEditingController();
  DateTime _date = DateTime.now();
  bool _saving = false;
  String? _error;

  @override
  void dispose() {
    _amountController.dispose();
    super.dispose();
  }

  double? get _parsedAmount {
    // add_transaction_page ile aynı parse: virgül ondalık ayıracı sayılır.
    final raw = _amountController.text.replaceAll(',', '.').trim();
    if (raw.isEmpty) return null;
    return double.tryParse(raw);
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _date,
      firstDate: DateTime(2015),
      lastDate: DateTime.now(),
    );
    if (picked != null) setState(() => _date = picked);
  }

  Future<void> _save() async {
    final amount = _parsedAmount;
    if (amount == null || amount < 0) {
      setState(() => _error = 'Geçerli bir tutar gir.');
      return;
    }
    setState(() {
      _saving = true;
      _error = null;
    });
    try {
      await widget.onSubmit(amount, _date);
    } catch (e) {
      if (mounted) setState(() => _error = e.toString());
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  /// Formüllü bilgi kutusu — kullanıcının "bu tutar neye yarıyor?"
  /// sorusuna cevap verir; her iki giriş noktasında da görünür.
  Widget _buildInfoBox(BuildContext context) {
    final c = context.colors;
    const formulaStyle = TextStyle(
      fontSize: 12,
      fontWeight: FontWeight.w600,
      height: 1.5,
    );
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: c.inputFill,
        borderRadius: BorderRadius.circular(AppColors.radiusM),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.info_outline, size: 15, color: c.accent),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  'Seçtiğin tarihte elindeki toplam nakdi gir '
                  '(cüzdan + banka hesapları). Karne bu noktadan '
                  'itibaren şöyle hesaplanır:',
                  style: TextStyle(
                    fontSize: 12,
                    height: 1.4,
                    color: c.textSecondary,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            'Nakit = açılış bakiyesi + gelirler − giderler\n'
            'Net değer = nakit + varlıkların güncel değeri',
            style: formulaStyle.copyWith(color: c.textPrimary),
          ),
          const SizedBox(height: 6),
          Text(
            'Net değerin ₺, \$ ve gram altın karşılığı güncel kurlarla '
            'her ay kaydedilir; alım gücün böyle takip edilir.',
            style: TextStyle(
              fontSize: 11.5,
              height: 1.4,
              color: c.textTertiary,
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildInfoBox(context),
        const SizedBox(height: 12),
        TextField(
          controller: _amountController,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          inputFormatters: [
            FilteringTextInputFormatter.allow(RegExp(r'[\d.,]')),
          ],
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w700,
            color: c.textPrimary,
          ),
          decoration: const InputDecoration(
            hintText: 'Nakit bakiye (₺)',
          ),
        ),
        const SizedBox(height: 10),
        InkWell(
          onTap: _saving ? null : _pickDate,
          borderRadius: BorderRadius.circular(AppColors.radiusM),
          child: Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
            decoration: BoxDecoration(
              color: c.inputFill,
              borderRadius: BorderRadius.circular(AppColors.radiusM),
            ),
            child: Row(
              children: [
                Icon(Icons.event_outlined, size: 18, color: c.textSecondary),
                const SizedBox(width: 10),
                Text(
                  formatShortDate(_date),
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: c.textPrimary,
                  ),
                ),
              ],
            ),
          ),
        ),
        if (_error != null) ...[
          const SizedBox(height: 8),
          Text(
            _error!,
            style: TextStyle(fontSize: 12.5, color: c.expense),
          ),
        ],
        const SizedBox(height: 12),
        GestureDetector(
          onTap: _saving ? null : _save,
          child: Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(vertical: 13),
            decoration: BoxDecoration(
              color: c.accent,
              borderRadius: BorderRadius.circular(AppColors.radiusM),
            ),
            child: Center(
              child: _saving
                  ? SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: c.onAccent,
                      ),
                    )
                  : Text(
                      widget.submitLabel,
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                        color: c.onAccent,
                      ),
                    ),
            ),
          ),
        ),
      ],
    );
  }
}
