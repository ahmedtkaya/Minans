import 'package:flutter/material.dart';
import '../widgets/add_transactions_page/header.dart';
import '../widgets/add_transactions_page/type_toggle.dart';
import '../widgets/add_transactions_page/amount_card.dart';
import '../widgets/add_transactions_page/category_field.dart';
import '../widgets/add_transactions_page/date_field.dart';
import '../widgets/add_transactions_page/note_field.dart';
import '../widgets/add_transactions_page/save_button.dart';
import '../widgets/add_transactions_page/card_selector.dart';
import '../widgets/add_transactions_page/recurring_payment_selector.dart';

import '../models/enums/category_enum.dart';
import '../services/firestore_service.dart';
import '../theme/app_colors.dart';
import '../models/transaction_model.dart';
import '../models/card_model.dart';
import '../models/recurring_payment_model.dart';

class AddTransactionPage extends StatefulWidget {
  const AddTransactionPage({super.key});

  @override
  State<AddTransactionPage> createState() => _AddTransactionPageState();
}

class _AddTransactionPageState extends State<AddTransactionPage> {
  String selectedType = "expense";
  Category selectedCategory = Category.food;
  DateTime selectedDate = DateTime.now();
  bool showSuccess = false;
  String? selectedCardId;
  String? selectedRecurringId;

  final TextEditingController amountController = TextEditingController();
  final TextEditingController noteController = TextEditingController();

  final _service = FirestoreService();

  // Kartlar ve sabit ödemeler açılışta bir kez çekilip state'te tutulur.
  List<CardModel> _cards = [];
  List<RecurringPaymentModel> _recurring = [];
  bool _cardsLoading = true;

  @override
  void initState() {
    super.initState();
    _loadCards();
    _loadRecurring();
  }

  Future<void> _loadCards() async {
    try {
      final cards = await _service.getCards().first;
      if (mounted) setState(() => _cards = cards);
    } catch (_) {
      // Kart çekilemezse boş liste ile devam et (nakit seçilebilir).
    } finally {
      if (mounted) setState(() => _cardsLoading = false);
    }
  }

  Future<void> _loadRecurring() async {
    try {
      final payments = await _service.watchRecurringPayments().first;
      if (mounted) setState(() => _recurring = payments);
    } catch (_) {
      // Sabit ödeme çekilemezse selector gizli kalır.
    }
  }

  void _applyRecurringPayment(RecurringPaymentModel payment) {
    setState(() {
      if (selectedRecurringId == payment.id) {
        // tekrar dokununca seçimi kaldır
        selectedRecurringId = null;
        amountController.clear();
        noteController.clear();
        return;
      }
      selectedRecurringId = payment.id;
      amountController.text = payment.amount.toStringAsFixed(2);
      noteController.text = payment.title;
      selectedCategory =
          payment.type == 'income' ? Category.salary : Category.other;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                child: Column(
                  children: [
                    Header(onClose: () => Navigator.pop(context)),

                    const SizedBox(height: 10),

                    TypeToggle(
                      selectedType: selectedType,
                      onChanged: (val) => setState(() {
                        selectedType = val;
                        selectedCardId = null;
                        selectedRecurringId = null;
                      }),
                    ),

                    const SizedBox(height: 20),

                    // Sabit ödemeler — seçili tipe göre filtrelenir
                    Builder(
                      builder: (context) {
                        final payments = _recurring
                            .where((p) => p.type == selectedType)
                            .toList();

                        if (payments.isEmpty) return const SizedBox.shrink();

                        return Column(
                          children: [
                            RecurringPaymentSelector(
                              payments: payments,
                              selectedPaymentId: selectedRecurringId,
                              onSelect: _applyRecurringPayment,
                            ),
                            const SizedBox(height: 16),
                          ],
                        );
                      },
                    ),

                    AmountCard(controller: amountController),

                    const SizedBox(height: 10),

                    if (selectedType == "expense")
                      _cardsLoading
                          ? const SizedBox(
                              height: 90,
                              child: Center(child: CircularProgressIndicator()),
                            )
                          : CardSelector(
                              cards: _cards,
                              selectedCardId: selectedCardId,
                              onSelect: (card) =>
                                  setState(() => selectedCardId = card.id),
                              onSelectCash: () => setState(
                                () => selectedCardId = CardSelector.cashId,
                              ),
                            ),

                    if (selectedType == "expense") const SizedBox(height: 10),

                    CategoryField(
                      selectedCategory: selectedCategory,
                      onSelect: (cat) => setState(() => selectedCategory = cat),
                      selectedType: selectedType,
                    ),

                    const SizedBox(height: 10),

                    DateField(
                      selectedDate: selectedDate,
                      onSelect: (date) => setState(() => selectedDate = date),
                    ),

                    const SizedBox(height: 12),

                    NoteField(controller: noteController),

                    _buildSuccessIndicator(),
                  ],
                ),
              ),
            ),

            SaveButton(onPressed: _saveTransaction),

            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }

  // ================= SAVE =================

  Future<void> _saveTransaction() async {
    final text = amountController.text.replaceAll(",", ".").trim();

    // ❗ boş kontrol
    if (text.isEmpty) {
      _showMessage("Tutar boş olamaz", isError: true);
      return;
    }

    final amount = double.tryParse(text);

    // ❗ geçersiz sayı
    if (amount == null || amount <= 0) {
      _showMessage("Geçerli bir tutar gir", isError: true);
      return;
    }

    // ❗ expense için ödeme yöntemi kontrolü
    if (selectedType == "expense" && selectedCardId == null) {
      _showMessage("Lütfen kart veya nakit seçin", isError: true);
      return;
    }

    try {
      final tx = TransactionModel(
        id: "",
        amount: amount,
        type: selectedType,
        category: selectedCategory.name,
        note: noteController.text.trim(),
        date: selectedDate,
        // nakit seçilirse cardId kaydedilmez; raporlar cardId'siz
        // harcamaları zaten "Nakit" olarak gösteriyor
        cardId: selectedType == "expense" && selectedCardId != CardSelector.cashId
            ? selectedCardId
            : null,
      );

      await _service.addTransaction(tx);

      setState(() {
        showSuccess = true;
      });

      // 1.5 saniye sonra kapat
      Future.delayed(const Duration(milliseconds: 500), () {
        //1500 idi
        if (mounted) {
          setState(() {
            showSuccess = false;
          });
        }
      });

      await Future.delayed(const Duration(milliseconds: 300)); //800 idi

      if (Navigator.canPop(context)) {
        Navigator.pop(context);
      }

      // 💡 opsiyonel: form temizleme
      amountController.clear();
      noteController.clear();
    } catch (e) {
      _showMessage("Kayıt sırasında hata oluştu", isError: true);
    }
  }

  // ================= MESSAGE =================

  void _showMessage(String message, {bool isError = false}) {
    final color = isError ? context.colors.expense : context.colors.income;
    final icon = isError ? Icons.error_outline : Icons.check_circle;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        duration: const Duration(seconds: 2),
        backgroundColor: Colors.transparent,
        elevation: 0,
        behavior: SnackBarBehavior.floating,
        margin: const EdgeInsets.all(16),
        content: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(16),
            boxShadow: [
              BoxShadow(
                color: color.withValues(alpha: 0.3),
                blurRadius: 10,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Row(
            children: [
              Icon(icon, color: Colors.white),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  message,
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSuccessIndicator() {
    return AnimatedOpacity(
      duration: const Duration(milliseconds: 100), //300 idi
      opacity: showSuccess ? 1 : 0,
      child: AnimatedScale(
        duration: const Duration(milliseconds: 100), //300 idi
        scale: showSuccess ? 1 : 0.5,
        child: Container(
          margin: const EdgeInsets.only(top: 12),
          width: 60,
          height: 60,
          decoration: BoxDecoration(
            color: context.colors.income,
            shape: BoxShape.circle,
            boxShadow: [
              BoxShadow(
                color: context.colors.income.withValues(alpha: 0.4),
                blurRadius: 12,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: const Center(
            child: Icon(Icons.check, color: Colors.white, size: 30),
          ),
        ),
      ),
    );
  }
}
