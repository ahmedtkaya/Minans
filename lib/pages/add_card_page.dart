import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../models/card_model.dart';
import '../models/enums/bank_enum.dart';
import '../models/enums/card_type_enum.dart';
import '../extensions/bank_extension.dart';
import '../services/firestore_service.dart';
import '../theme/app_colors.dart';
import '../widgets/cards_page/card_preview_widget.dart';

class AddCardPage extends StatefulWidget {
  const AddCardPage({super.key});

  @override
  State<AddCardPage> createState() => _AddCardPageState();
}

class _AddCardPageState extends State<AddCardPage> {
  final _digitController = TextEditingController();
  BankType _bank = BankType.garantiBbva;
  CardType _cardType = CardType.debit;
  bool _isSaving = false;

  final _service = FirestoreService();

  @override
  void initState() {
    super.initState();
    _digitController.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _digitController.dispose();
    super.dispose();
  }

  String get _lastFour => _digitController.text.trim();

  Future<void> _save() async {
    if (_lastFour.length != 4) {
      _showError('Lütfen 4 haneli kart numarasını girin');
      return;
    }

    setState(() => _isSaving = true);

    try {
      await _service.addCard(
        CardModel(
          id: '',
          lastFourDigits: _lastFour,
          bank: _bank,
          cardType: _cardType,
          createdAt: DateTime.now(),
        ),
      );
      if (mounted) Navigator.pop(context);
    } catch (e) {
      _showError('Kart eklenemedi: $e');
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  void _showError(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(msg),
        backgroundColor: context.colors.expense,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );
  }

  void _pickBank() async {
    final picked = await showModalBottomSheet<BankType>(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => _BankPicker(selected: _bank),
    );
    if (picked != null) setState(() => _bank = picked);
  }

  @override
  Widget build(BuildContext context) {
    final accent = context.colors.accent;

    return Scaffold(
      appBar: AppBar(),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 8),

            // Kart önizleme
            CardPreviewWidget(
              lastFour: _lastFour,
              bank: _bank,
              cardType: _cardType,
            ),
            const SizedBox(height: 24),

            // Kart türü
            _SectionLabel('Kart Türü'),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: _TypeChip(
                    label: 'Banka Kartı',
                    icon: Icons.account_balance_wallet_outlined,
                    isSelected: _cardType == CardType.debit,
                    color: context.colors.accent,
                    onTap: () => setState(() => _cardType = CardType.debit),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _TypeChip(
                    label: 'Kredi Kartı',
                    icon: Icons.credit_card_outlined,
                    isSelected: _cardType == CardType.credit,
                    color: context.colors.accent,
                    onTap: () => setState(() => _cardType = CardType.credit),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),

            // Form alanları
            _SectionLabel('Kart Bilgileri'),
            const SizedBox(height: 8),
            _FormCard(
              children: [
                // Son 4 hane
                _FormField(
                  icon: Icons.credit_card_outlined,
                  label: 'Son 4 Hane',
                  child: TextField(
                    controller: _digitController,
                    keyboardType: TextInputType.number,
                    maxLength: 4,
                    textAlign: TextAlign.right,
                    inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                    ),
                    decoration: const InputDecoration(
                      counterText: '',
                      border: InputBorder.none,
                      isDense: true,
                      contentPadding: EdgeInsets.zero,
                      hintText: '0000',
                    ),
                  ),
                ),
                _divider(),
                // Banka seçimi
                GestureDetector(
                  onTap: _pickBank,
                  behavior: HitTestBehavior.opaque,
                  child: _FormField(
                    icon: Icons.account_balance_outlined,
                    label: 'Banka',
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        Flexible(
                          child: Text(
                            _bank.label,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            textAlign: TextAlign.end,
                            style: const TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
                        const SizedBox(width: 4),
                        Icon(
                          Icons.chevron_right_rounded,
                          size: 18,
                          color: context.colors.textTertiary,
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 32),

            // Kaydet butonu
            SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton(
                onPressed: _isSaving ? null : _save,
                style: ElevatedButton.styleFrom(
                  backgroundColor: accent,
                  foregroundColor: context.colors.onAccent,
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(AppColors.radiusL),
                  ),
                ),
                child: _isSaving
                    ? SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: context.colors.onAccent,
                        ),
                      )
                    : Text(
                        'Kaydet',
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                          color: context.colors.onAccent,
                        ),
                      ),
              ),
            ),
            const SizedBox(height: 24),
            Text(
              " - Yalnızca hatırlatmak amacıyla kartınızın son dört hanesini giriniz.",
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w500,
                color: context.colors.textSecondary,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _divider() => Divider(
    height: 0,
    thickness: 0.5,
    indent: 52,
    endIndent: 0,
    color: context.colors.cardBorder,
  );
}

// ── Banka seçici bottom sheet ─────────────────────────────────────────────────

class _BankPicker extends StatelessWidget {
  final BankType selected;
  const _BankPicker({required this.selected});

  @override
  Widget build(BuildContext context) {
    return ConstrainedBox(
      constraints: BoxConstraints(
        maxHeight: MediaQuery.of(context).size.height * 0.85,
      ),
      child: Container(
        color: context.colors.surface,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SizedBox(height: 12),
            Container(
              width: 36,
              height: 4,
              decoration: BoxDecoration(
                color: context.colors.cardBorder,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const SizedBox(height: 16),
            const Text(
              'Banka Seç',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 16),
            Flexible(
              child: GridView.count(
                crossAxisCount: 4,
                shrinkWrap: true,
                mainAxisSpacing: 12,
                crossAxisSpacing: 12,
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                physics: const BouncingScrollPhysics(),
                childAspectRatio: 0.82,
                children: BankType.values.map((b) {
                  final isSelected = b == selected;
                  return GestureDetector(
                    onTap: () => Navigator.pop(context, b),
                    child: Container(
                      decoration: BoxDecoration(
                        color: isSelected
                            ? b.color.withValues(alpha: 0.15)
                            : context.colors.surfaceVariant,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: isSelected ? b.color : Colors.transparent,
                          width: 2,
                        ),
                      ),
                      padding: const EdgeInsets.symmetric(vertical: 6),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Container(
                            width: 40,
                            height: 40,
                            padding: b.logoAsset != null
                                ? const EdgeInsets.all(6)
                                : null,
                            decoration: BoxDecoration(
                              color: b.logoAsset != null
                                  ? Colors.white
                                  : b.color.withValues(alpha: 0.15),
                              shape: BoxShape.circle,
                            ),
                            child: b.logoAsset != null
                                ? Image.asset(
                                    b.logoAsset!,
                                    fit: BoxFit.contain,
                                    cacheWidth: 112,
                                    errorBuilder: (_, _, _) => Icon(
                                      Icons.account_balance_outlined,
                                      size: 20,
                                      color: b.color,
                                    ),
                                  )
                                : Icon(
                                    Icons.account_balance_outlined,
                                    size: 20,
                                    color: b.color,
                                  ),
                          ),
                          const SizedBox(height: 8),
                          Flexible(
                            child: Text(
                              b.label,
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: isSelected
                                    ? FontWeight.w700
                                    : FontWeight.w500,
                                color: isSelected
                                    ? context.colors.textPrimary
                                    : context.colors.textSecondary,
                              ),
                              textAlign: TextAlign.center,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                }).toList(),
              ),
            ),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }
}

// ── Yardımcı widget'lar ───────────────────────────────────────────────────────

class _SectionLabel extends StatelessWidget {
  final String text;
  const _SectionLabel(this.text);

  @override
  Widget build(BuildContext context) => Text(
    text,
    style: TextStyle(
      fontSize: 12,
      fontWeight: FontWeight.w500,
      color: context.colors.textSecondary,
      letterSpacing: 0.3,
    ),
  );
}

class _FormCard extends StatelessWidget {
  final List<Widget> children;
  const _FormCard({required this.children});

  @override
  Widget build(BuildContext context) => Container(
    decoration: BoxDecoration(
      color: context.colors.surface,
      borderRadius: BorderRadius.circular(16),
      border: Border.all(color: context.colors.cardBorder, width: 0.5),
    ),
    child: Column(children: children),
  );
}

// SONRA — child SizedBox ile kısıtlandı
class _FormField extends StatelessWidget {
  final IconData icon;
  final String label;
  final Widget child;
  const _FormField({
    required this.icon,
    required this.label,
    required this.child,
  });

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
    child: Row(
      children: [
        Icon(icon, size: 20, color: context.colors.textTertiary),
        const SizedBox(width: 12),
        Text(
          label,
          style: TextStyle(fontSize: 13, color: context.colors.textSecondary),
        ),
        const SizedBox(width: 12),
        // Değer alanı kalan genişliği alır; uzun içerik taşmaz.
        Expanded(child: child),
      ],
    ),
  );
}

class _TypeChip extends StatelessWidget {
  final String label;
  final IconData icon;
  final bool isSelected;
  final Color color;
  final VoidCallback onTap;
  const _TypeChip({
    required this.label,
    required this.icon,
    required this.isSelected,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) => GestureDetector(
    onTap: onTap,
    child: AnimatedContainer(
      duration: const Duration(milliseconds: 180),
      padding: const EdgeInsets.symmetric(vertical: 12),
      decoration: BoxDecoration(
        color: isSelected ? color : context.colors.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: isSelected ? color : context.colors.cardBorder,
          width: 0.5,
        ),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            icon,
            size: 20,
            color: isSelected
                ? context.colors.onAccent
                : context.colors.textSecondary,
          ),
          const SizedBox(height: 4),
          Text(
            label,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w700,
              color: isSelected
                  ? context.colors.onAccent
                  : context.colors.textSecondary,
            ),
          ),
        ],
      ),
    ),
  );
}
