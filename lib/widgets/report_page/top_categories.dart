import 'package:flutter/material.dart';
import '../../models/enums/time_filter_enum.dart';
import '../../services/firestore_service.dart';
import 'category_card.dart';

class TopCategories extends StatelessWidget {
  final FirestoreService service;
  final TimeFilterType filter;

  const TopCategories({super.key, required this.service, required this.filter});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<Map<String, double>>(
      stream: service.getTopCategories(filter),
      builder: (context, snapshot) {
        if (!snapshot.hasData || snapshot.data!.isEmpty) {
          return Padding(
            padding: const EdgeInsets.symmetric(vertical: 24),
            child: Center(
              child: Text(
                'Veri bulunamadı.',
                style: TextStyle(
                  color: Theme.of(
                    context,
                  ).colorScheme.onSurface.withValues(alpha: 0.4),
                ),
              ),
            ),
          );
        }

        final sorted = snapshot.data!.entries.toList()
          ..sort((a, b) => b.value.compareTo(a.value));

        final top3 = sorted.take(8).toList();
        final total = sorted.fold<double>(0, (s, e) => s + e.value);

        return Column(
          children: top3.map((e) {
            final pct = total > 0 ? e.value / total * 100 : 0.0;
            return CategoryCard(category: e.key, amount: e.value, percent: pct);
          }).toList(),
        );
      },
    );
  }
}
