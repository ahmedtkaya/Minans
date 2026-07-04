import 'package:flutter/material.dart';
import '../../models/recurring_payment_model.dart';
import '../../theme/app_colors.dart';

class RecurringPaymentSelector extends StatelessWidget {
  final List<RecurringPaymentModel> payments;
  final String? selectedPaymentId;
  final Function(RecurringPaymentModel) onSelect;

  const RecurringPaymentSelector({
    super.key,
    required this.payments,
    required this.selectedPaymentId,
    required this.onSelect,
  });

  @override
  Widget build(BuildContext context) {
    if (payments.isEmpty) return const SizedBox.shrink();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Text(
            'Sabit Ödemeler',
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: context.colors.textPrimary,
            ),
          ),
        ),
        const SizedBox(height: 8),
        SizedBox(
          height: 44,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            itemCount: payments.length,
            itemBuilder: (_, index) {
              final payment = payments[index];
              final isSelected = selectedPaymentId == payment.id;
              final isIncome = payment.type == 'income';
              final color = isIncome
                  ? context.colors.income
                  : context.colors.expense;

              return GestureDetector(
                onTap: () => onSelect(payment),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 150),
                  margin: const EdgeInsets.only(right: 8),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 10,
                  ),
                  decoration: BoxDecoration(
                    color: isSelected ? color : context.colors.surface,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(
                      color: isSelected
                          ? color
                          : context.colors.cardBorder,
                      width: 0.5,
                    ),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        Icons.repeat_rounded,
                        size: 14,
                        color: isSelected ? Colors.white : color,
                      ),
                      const SizedBox(width: 6),
                      Text(
                        payment.title,
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: isSelected
                              ? Colors.white
                              : context.colors.textPrimary,
                        ),
                      ),
                      const SizedBox(width: 6),
                      Text(
                        '₺${payment.amount.toStringAsFixed(2)}',
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                          color: isSelected ? Colors.white : color,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}
