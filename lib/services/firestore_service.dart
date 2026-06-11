import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:my_financial_v1/models/asset_model.dart';
import '../models/enums/time_filter_enum.dart';
import '../models/transaction_model.dart';
import '../models/goal_model.dart';
import '../models/card_model.dart';
import '../models/recurring_payment_model.dart';

class FirestoreService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;
  final FirebaseAuth _fba = FirebaseAuth.instance;

  static const String _transactions = 'transactions';
  static const String _goals = 'goals';
  static const String _assets = 'assets';
  static const String _cards = 'cards';
  static const String _recurringPayments = 'recurring_payments';

  // ─── Kullanıcıya özel koleksiyon yolu ────────────────────────────────────
  // Tüm sorgular bu üzerinden gidiyor. UID değişirse otomatik doğru yolu bulur.

  String get _uid => _fba.currentUser!.uid;

  CollectionReference<Map<String, dynamic>> _col(String name) =>
      _db.collection('users').doc(_uid).collection(name);

  // ─── Helpers ──────────────────────────────────────────────────────────────

  DateTime _getStartDate(TimeFilterType filter) {
    final now = DateTime.now();
    switch (filter) {
      case TimeFilterType.today:
        return DateTime(now.year, now.month, now.day);
      case TimeFilterType.week:
        return now.subtract(Duration(days: now.weekday - 1));
      case TimeFilterType.month:
        return DateTime(now.year, now.month, 1);
      case TimeFilterType.year:
        return DateTime(now.year, 1, 1);
    }
  }

  double _parseAmount(dynamic raw) =>
      double.tryParse(raw?.toString() ?? '') ?? 0.0;

  bool _isAfterStart(DateTime date, DateTime start) => !date.isBefore(start);

  // ─── Transactions ──────────────────────────────────────────────────────────

  Future<void> addTransaction(TransactionModel tx) async {
    try {
      final docRef = _col(_transactions).doc();
      await docRef.set({
        ...tx.toMap(),
        'id': docRef.id,
        'createdAt': FieldValue.serverTimestamp(),
      });
    } catch (e) {
      throw Exception('Transaction eklenemedi: $e');
    }
  }

  Stream<List<TransactionModel>> watchTransactions() {
    return _col(_transactions)
        .orderBy('date', descending: true)
        .snapshots()
        .map(
          (s) => s.docs
              .map((d) => TransactionModel.fromMap(d.id, d.data()))
              .toList(),
        );
  }

  Future<void> deleteTransaction(String id) async {
    try {
      await _col(_transactions).doc(id).delete();
    } catch (e) {
      throw Exception('Transaction silinemedi: $e');
    }
  }

  // ─── Goals ────────────────────────────────────────────────────────────────

  Future<void> addGoal(GoalModel goal) async {
    try {
      final docRef = _col(_goals).doc();
      await docRef.set({
        ...goal.toMap(),
        'id': docRef.id,
        'createdAt': FieldValue.serverTimestamp(),
      });
    } catch (e) {
      throw Exception('Goal eklenemedi: $e');
    }
  }

  Stream<List<GoalModel>> watchGoals() {
    return _col(_goals)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map(
          (s) => s.docs.map((d) => GoalModel.fromMap(d.id, d.data())).toList(),
        );
  }

  Future<void> deleteGoal(String id) async {
    try {
      await _col(_goals).doc(id).delete();
    } catch (e) {
      throw Exception('Goal silinemedi: $e');
    }
  }

  // ─── Balance / Stats ──────────────────────────────────────────────────────

  Stream<double> getTotalBalance() {
    return _col(_transactions).snapshots().map((s) {
      double balance = 0;
      for (final doc in s.docs) {
        final data = doc.data();
        final amount = _parseAmount(data['amount']);
        final type = data['type']?.toString().toLowerCase() ?? '';
        balance += type == 'income' ? amount : -amount;
      }
      return balance;
    });
  }

  Stream<double> getMonthlyChangePercent() {
    return _col(_transactions).snapshots().map((s) {
      double thisMonth = 0, lastMonth = 0;
      final now = DateTime.now();
      final lastMonthDate = now.month == 1
          ? DateTime(now.year - 1, 12)
          : DateTime(now.year, now.month - 1);

      for (final doc in s.docs) {
        final data = doc.data();
        final amount = _parseAmount(data['amount']);
        final type = data['type']?.toString().toLowerCase() ?? '';
        final date = (data['date'] as Timestamp).toDate();
        final net = type == 'income' ? amount : -amount;

        if (date.year == now.year && date.month == now.month) {
          thisMonth += net;
        } else if (date.year == lastMonthDate.year &&
            date.month == lastMonthDate.month) {
          lastMonth += net;
        }
      }

      if (lastMonth == 0) return 0.0;
      return ((thisMonth - lastMonth) / lastMonth.abs()) * 100;
    });
  }

  Stream<double> getFilteredBalance(TimeFilterType filter) {
    return _col(_transactions).snapshots().map((s) {
      final start = _getStartDate(filter);
      double total = 0;
      for (final doc in s.docs) {
        final data = doc.data();
        final amount = _parseAmount(data['amount']);
        final type = data['type']?.toString().toLowerCase() ?? '';
        final date = (data['date'] as Timestamp).toDate();
        if (!_isAfterStart(date, start)) continue;
        total += type == 'income' ? amount : -amount;
      }
      return total;
    });
  }

  Stream<Map<String, double>> getIncomeExpense(TimeFilterType filter) {
    return _col(_transactions).snapshots().map((s) {
      final start = _getStartDate(filter);
      double income = 0, expense = 0;
      for (final doc in s.docs) {
        final data = doc.data();
        final amount = _parseAmount(data['amount']);
        final type = data['type']?.toString().toLowerCase() ?? '';
        final date = (data['date'] as Timestamp).toDate();
        if (!_isAfterStart(date, start)) continue;
        if (type == 'income') income += amount;
        if (type == 'expense') expense += amount;
      }
      return {'income': income, 'expense': expense};
    });
  }

  Stream<Map<String, double>> getExpenseByCategory(TimeFilterType filter) {
    return _col(_transactions).snapshots().map((s) {
      final start = _getStartDate(filter);
      final Map<String, double> totals = {};
      for (final doc in s.docs) {
        final data = doc.data();
        if (data['type'] != 'expense') continue;
        final date = (data['date'] as Timestamp).toDate();
        if (!_isAfterStart(date, start)) continue;
        final amount = _parseAmount(data['amount']);
        final category = data['category']?.toString() ?? 'other';
        totals[category] = (totals[category] ?? 0) + amount;
      }
      return totals;
    });
  }

  Stream<Map<String, double>> getExpenseByCard(TimeFilterType filter) {
    return _col(_transactions).snapshots().map((s) {
      final start = _getStartDate(filter);
      final Map<String, double> result = {};
      for (final doc in s.docs) {
        final data = doc.data();
        if (data['type'] != 'expense') continue;
        final date = (data['date'] as Timestamp).toDate();
        if (!_isAfterStart(date, start)) continue;
        final amount = _parseAmount(data['amount']);
        final cardId = data['cardId']?.toString() ?? 'cash';
        result[cardId] = (result[cardId] ?? 0) + amount;
      }
      return result;
    });
  }

  // ─── Report ───────────────────────────────────────────────────────────────

  Stream<double> getTotalExpense(TimeFilterType filter) {
    return _col(_transactions).snapshots().map((s) {
      final start = _getStartDate(filter);
      double total = 0;
      for (final doc in s.docs) {
        final data = doc.data();
        if (data['type'] != 'expense') continue;
        final date = (data['date'] as Timestamp).toDate();
        if (!_isAfterStart(date, start)) continue;
        total += _parseAmount(data['amount']);
      }
      return total;
    });
  }

  Stream<List<double>> getExpenseTrend(TimeFilterType filter) {
    return _col(_transactions).snapshots().map((s) {
      final now = DateTime.now();
      final start = _getStartDate(filter);
      final List<double> buckets = [0, 0, 0, 0];
      for (final doc in s.docs) {
        final data = doc.data();
        if (data['type'] != 'expense') continue;
        final date = (data['date'] as Timestamp).toDate();
        if (!_isAfterStart(date, start)) continue;
        final diff = now.difference(date).inDays;
        final index = diff <= 7
            ? 3
            : diff <= 14
            ? 2
            : diff <= 21
            ? 1
            : 0;
        buckets[index] += _parseAmount(data['amount']);
      }
      return buckets;
    });
  }

  Stream<Map<String, double>> getTopCategories(TimeFilterType filter) =>
      getExpenseByCategory(filter);

  // ─── Assets ───────────────────────────────────────────────────────────────

  Future<void> addAsset(AssetModel asset) async {
    final docRef = _col(_assets).doc();
    await docRef.set({...asset.toMap(), 'id': docRef.id});
  }

  Stream<List<AssetModel>> getAssets() {
    return _col(_assets)
        .orderBy('date', descending: true)
        .snapshots()
        .map(
          (s) => s.docs.map((d) => AssetModel.fromMap(d.id, d.data())).toList(),
        );
  }

  Stream<double> getTotalAssetValue() {
    return _col(_assets).snapshots().map((s) {
      double total = 0;
      for (final doc in s.docs) {
        final data = doc.data();
        final qty = (data['quantity'] as num).toDouble();
        final price = (data['buyPrice'] as num).toDouble();
        total += qty * price;
      }
      return total;
    });
  }

  Future<void> sellAsset({
    required String type,
    required double sellQuantity,
    required double sellPrice,
  }) async {
    final snapshot = await _col(
      _assets,
    ).orderBy('date', descending: false).get();

    final buyDocs = snapshot.docs
        .where((d) => d.data()['type'] == type)
        .where((d) => (d.data()['transactionType'] ?? 'buy') == 'buy')
        .toList();

    if (buyDocs.isEmpty) throw Exception('Satılacak varlık bulunamadı');

    final totalOwned = buyDocs.fold<double>(
      0,
      (sum, d) => sum + (d.data()['quantity'] as num).toDouble(),
    );

    if (sellQuantity > totalOwned) {
      throw Exception(
        'Yetersiz miktar. Mevcut: ${totalOwned.toStringAsFixed(2)}',
      );
    }

    double remaining = sellQuantity;
    final batch = _db.batch();

    for (final doc in buyDocs) {
      if (remaining <= 0) break;
      final qty = (doc.data()['quantity'] as num).toDouble();
      if (qty <= remaining) {
        batch.delete(doc.reference);
        remaining -= qty;
      } else {
        batch.update(doc.reference, {'quantity': qty - remaining});
        remaining = 0;
      }
    }

    final saleRef = _col(_assets).doc();
    batch.set(saleRef, {
      'id': saleRef.id,
      'type': type,
      'quantity': sellQuantity,
      'buyPrice': sellPrice,
      'date': DateTime.now(),
      'transactionType': 'sell',
      'createdAt': FieldValue.serverTimestamp(),
    });

    final txRef = _col(_transactions).doc();
    batch.set(txRef, {
      'id': txRef.id,
      'amount': sellQuantity * sellPrice,
      'type': 'income',
      'category': 'asset_sale',
      'note': 'Varlık satışı ($type)',
      'date': DateTime.now(),
      'createdAt': FieldValue.serverTimestamp(),
    });

    await batch.commit();
  }

  Stream<({double monthlyProfit, double changePercent})>
  getMonthlyAssetStats() {
    return _col(_assets).snapshots().map((s) {
      final now = DateTime.now();
      final thisMonthStart = DateTime(now.year, now.month, 1);
      double thisMonthNet = 0, prevTotal = 0;

      for (final doc in s.docs) {
        final data = doc.data();
        final qty = (data['quantity'] as num).toDouble();
        final price = (data['buyPrice'] as num).toDouble();
        final value = qty * price;
        final date = (data['date'] as Timestamp).toDate();
        final isBuy = (data['transactionType'] ?? 'buy') == 'buy';

        if (!date.isBefore(thisMonthStart)) {
          thisMonthNet += isBuy ? value : -value;
        } else if (isBuy) {
          prevTotal += value;
        }
      }

      final pct = prevTotal > 0 ? (thisMonthNet / prevTotal) * 100 : 0.0;
      return (monthlyProfit: thisMonthNet, changePercent: pct);
    });
  }

  // ─── Cards ────────────────────────────────────────────────────────────────

  Future<void> addCard(CardModel card) async {
    try {
      final docRef = _col(_cards).doc();
      await docRef.set({
        ...card.toMap(),
        'id': docRef.id,
        'createdAt': FieldValue.serverTimestamp(),
      });
    } catch (e) {
      throw Exception('Kart eklenemedi: $e');
    }
  }

  Stream<List<CardModel>> getCards() {
    return _col(_cards)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map(
          (s) => s.docs.map((d) => CardModel.fromMap(d.id, d.data())).toList(),
        );
  }

  Future<void> deleteCard(String id) async {
    try {
      await _col(_cards).doc(id).delete();
    } catch (e) {
      throw Exception('Kart silinemedi: $e');
    }
  }

  // ─── Sabit Ödemeler ───────────────────────────────────────────────────────

  Future<void> addRecurringPayment(RecurringPaymentModel payment) async {
    try {
      final docRef = _col(_recurringPayments).doc();
      await docRef.set({
        ...payment.toMap(),
        'id': docRef.id,
        'createdAt': FieldValue.serverTimestamp(),
      });
    } catch (e) {
      throw Exception('Sabit ödeme eklenemedi: $e');
    }
  }

  Stream<List<RecurringPaymentModel>> watchRecurringPayments() {
    return _col(_recurringPayments)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map(
          (s) => s.docs
              .map((d) => RecurringPaymentModel.fromMap(d.id, d.data()))
              .toList(),
        );
  }

  Future<void> deleteRecurringPayment(String id) async {
    try {
      await _col(_recurringPayments).doc(id).delete();
    } catch (e) {
      throw Exception('Sabit ödeme silinemedi: $e');
    }
  }
}
