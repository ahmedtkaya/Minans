import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:my_financial_v1/models/asset_model.dart';
import '../models/enums/time_filter_enum.dart';
import '../models/transaction_model.dart';
import '../models/goal_model.dart';
import '../models/card_model.dart';

class FirestoreService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  static const String _transactions = 'transactions';
  static const String _goals = 'goals';
  static const String _assets = 'assets';

  // ─── Helpers ────────────────────────────────────────────────────────────────

  DateTime _getStartDate(TimeFilterType filter) {
    final now = DateTime.now();
    switch (filter) {
      case TimeFilterType.today:
        return DateTime(now.year, now.month, now.day);
      case TimeFilterType.week:
        return now.subtract(Duration(days: now.weekday - 1)); // pazartesi başı
      case TimeFilterType.month:
        return DateTime(now.year, now.month, 1);
      case TimeFilterType.year:
        return DateTime(now.year, 1, 1);
    }
  }

  double _parseAmount(dynamic raw) =>
      double.tryParse(raw?.toString() ?? '') ?? 0.0;

  bool _isAfterStart(DateTime date, DateTime start) => !date.isBefore(start);

  // ─── Transactions ────────────────────────────────────────────────────────────

  Future<void> addTransaction(TransactionModel tx) async {
    try {
      final docRef = _db.collection(_transactions).doc();
      await docRef.set({
        ...tx.toMap(),
        'id': docRef.id,
        'createdAt': FieldValue.serverTimestamp(),
      });
    } catch (e) {
      throw Exception('Transaction eklenemedi: $e');
    }
  }

  /// Tüm işlemleri tarih sırasıyla dinler.
  Stream<List<TransactionModel>> watchTransactions() {
    return _db
        .collection(_transactions)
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
      await _db.collection(_transactions).doc(id).delete();
    } catch (e) {
      throw Exception('Transaction silinemedi: $e');
    }
  }

  // ─── Goals ───────────────────────────────────────────────────────────────────

  Future<void> addGoal(GoalModel goal) async {
    try {
      final docRef = _db.collection(_goals).doc();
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
    return _db
        .collection(_goals)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map(
          (s) => s.docs.map((d) => GoalModel.fromMap(d.id, d.data())).toList(),
        );
  }

  Future<void> deleteGoal(String id) async {
    try {
      await _db.collection(_goals).doc(id).delete();
    } catch (e) {
      throw Exception('Goal silinemedi: $e');
    }
  }

  // ─── Balance / Stats ─────────────────────────────────────────────────────────

  /// Tüm zamanların net bakiyesi (income − expense).
  Stream<double> getTotalBalance() {
    return _db.collection(_transactions).snapshots().map((s) {
      double balance = 0;
      for (final doc in s.docs) {
        final data = doc.data();
        final amount = _parseAmount(data['amount']);
        final type = data['type']?.toString().toLowerCase() ?? '';
        if (type == 'income') {
          balance += amount;
        } else if (type == 'expense') {
          balance -= amount;
        }
      }
      return balance;
    });
  }

  /// Bu ay ile geçen ayın net bakiyesini karşılaştırarak yüzde değişimi döner.
  Stream<double> getMonthlyChangePercent() {
    return _db.collection(_transactions).snapshots().map((s) {
      double thisMonth = 0;
      double lastMonth = 0;
      final now = DateTime.now();

      // Güvenli "geçen ay" hesabı (Ocak → Aralık yılı geri alır)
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

      if (lastMonth == 0) return 0;
      return ((thisMonth - lastMonth) / lastMonth.abs()) * 100;
    });
  }

  /// Seçili filtreye göre net bakiye.
  Stream<double> getFilteredBalance(TimeFilterType filter) {
    return _db.collection(_transactions).snapshots().map((s) {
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

  /// Seçili filtreye göre toplam gelir ve gider.
  Stream<Map<String, double>> getIncomeExpense(TimeFilterType filter) {
    return _db.collection(_transactions).snapshots().map((s) {
      final start = _getStartDate(filter);
      double income = 0;
      double expense = 0;
      for (final doc in s.docs) {
        final data = doc.data();
        final amount = _parseAmount(data['amount']);
        final type = data['type']?.toString().toLowerCase() ?? '';
        final date = (data['date'] as Timestamp).toDate();
        if (!_isAfterStart(date, start)) continue;
        if (type == 'income') {
          income += amount;
        } else if (type == 'expense') {
          expense += amount;
        }
      }
      return {'income': income, 'expense': expense};
    });
  }

  /// Seçili filtreye göre kategorilere göre gider dağılımı.
  Stream<Map<String, double>> getExpenseByCategory(TimeFilterType filter) {
    return _db.collection(_transactions).snapshots().map((s) {
      final start = _getStartDate(filter);
      final Map<String, double> totals = {};
      for (final doc in s.docs) {
        final data = doc.data();
        final type = data['type'];
        if (type != 'expense') continue;
        final date = (data['date'] as Timestamp).toDate();
        if (!_isAfterStart(date, start)) continue;
        final amount = _parseAmount(data['amount']);
        final category = data['category']?.toString() ?? 'other';
        totals[category] = (totals[category] ?? 0) + amount;
      }
      return totals;
    });
  }

  // ─── Report ───────────────────────────────────────────────────────────────────

  /// Seçili filtreye göre toplam gider.
  Stream<double> getTotalExpense(TimeFilterType filter) {
    return _db.collection(_transactions).snapshots().map((s) {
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

  /// Giderleri 4 haftalık bucket'lara böler: [3+ hafta önce, 2-3 hafta, 1-2 hafta, bu hafta].
  Stream<List<double>> getExpenseTrend(TimeFilterType filter) {
    return _db.collection(_transactions).snapshots().map((s) {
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

  //---------ASSETS-----------

  Future<void> addAsset(AssetModel asset) async {
    final docRef = _db.collection(_assets).doc();

    await docRef.set({...asset.toMap(), 'id': docRef.id});
  }

  Stream<List<AssetModel>> getAssets() {
    return _db
        .collection(_assets)
        .orderBy('date', descending: true)
        .snapshots()
        .map((snapshot) {
          return snapshot.docs
              .map((doc) => AssetModel.fromMap(doc.id, doc.data()))
              .toList();
        });
  }

  Stream<double> getTotalAssetValue() {
    return _db.collection(_assets).snapshots().map((snapshot) {
      double total = 0;

      for (var doc in snapshot.docs) {
        final data = doc.data();

        final qty = (data['quantity'] as num).toDouble();
        final price = (data['buyPrice'] as num).toDouble();

        total += qty * price;
      }

      return total;
    });
  }

  // firestore_service.dart içindeki sellAsset metodunu bununla değiştir.

  Future<void> sellAsset({
    required String type,
    required double sellQuantity,
    required double sellPrice,
  }) async {
    final snapshot = await _db
        .collection(_assets)
        .orderBy('date', descending: false)
        .get();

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

    final batch = _db.batch();
    double remaining = sellQuantity;

    // FIFO: alım kayıtlarını düş
    // Silinen/güncellenen kayıtların buyPrice'ı önemli değil artık —
    // assets toplamına satış fiyatından yansıyacak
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

    // Satış kaydı buyPrice = sellPrice olarak ekleniyor.
    // Böylece assets toplamı: quantity × sellPrice kadar düşer (tam satış tutarı).
    final saleRef = _db.collection(_assets).doc();
    batch.set(saleRef, {
      'id': saleRef.id,
      'type': type,
      'quantity': sellQuantity,
      'buyPrice': sellPrice, // ← satış fiyatı = bu kadar düşer assets'ten
      'date': DateTime.now(),
      'transactionType': 'sell',
      'createdAt': FieldValue.serverTimestamp(),
    });

    // Aynı tutar transactions'a income olarak geçer
    final saleAmount = sellQuantity * sellPrice;
    final txRef = _db.collection(_transactions).doc();
    batch.set(txRef, {
      'id': txRef.id,
      'amount': saleAmount,
      'type': 'income',
      'category': 'asset_sale',
      'note':
          '${_assetLabel(type)} satışı (${_fmtQty(sellQuantity)} ${_unit(type)} × ₺${sellPrice.toStringAsFixed(2)})',
      'date': DateTime.now(),
      'createdAt': FieldValue.serverTimestamp(),
    });

    await batch.commit();
  }

  String _assetLabel(String type) {
    switch (type) {
      case 'gold':
        return 'Altın';
      case 'usd':
        return 'Dolar';
      case 'eur':
        return 'Euro';
      default:
        return type;
    }
  }

  //toplam varlıktan satıştutarı düşmüyor onu bir ara hallet
  String _unit(String type) {
    switch (type) {
      case 'gold':
        return 'gram';
      case 'usd':
        return 'USD';
      case 'eur':
        return 'EUR';
      default:
        return '';
    }
  }

  String _fmtQty(double v) =>
      v % 1 == 0 ? v.toStringAsFixed(0) : v.toStringAsFixed(2);

  // firestore_service.dart içine _assets bloğuna ekle

  /// Bu ay alınan varlıkların net TRY değerini ve geçen aya göre
  /// yüzde değişimini döner.
  Stream<({double monthlyProfit, double changePercent})>
  getMonthlyAssetStats() {
    return _db.collection(_assets).snapshots().map((snapshot) {
      final now = DateTime.now();
      final thisMonthStart = DateTime(now.year, now.month, 1);
      final lastMonthStart = DateTime(
        now.year,
        now.month - 1 == 0 ? 12 : now.month - 1,
        1,
        0,
        0,
        0,
        0,
        now.month == 1 ? now.year - 1 : now.year,
      );
      // Daha temiz yol:
      final lastMonthDate = now.month == 1
          ? DateTime(now.year - 1, 12, 1)
          : DateTime(now.year, now.month - 1, 1);

      double thisMonthNet = 0; // bu ay alım − satım
      double lastMonthTotal = 0; // geçen ay sonu toplam varlık değeri

      for (final doc in snapshot.docs) {
        final data = doc.data();
        final qty = (data['quantity'] as num).toDouble();
        final price = (data['buyPrice'] as num).toDouble();
        final value = qty * price;
        final date = (data['date'] as Timestamp).toDate();
        final type = data['transactionType'] ?? 'buy';

        // Bu ayki net akış
        if (!date.isBefore(thisMonthStart)) {
          thisMonthNet += type == 'buy' ? value : -value;
        }

        // Geçen ay başından bu ay başına kadar olan tüm buy kayıtları
        // geçen ayın portföy değerini oluşturur
        if (date.isBefore(thisMonthStart) && type == 'buy') {
          lastMonthTotal += value;
        }
      }

      final changePercent = lastMonthTotal > 0
          ? (thisMonthNet / lastMonthTotal) * 100
          : 0.0;

      return (monthlyProfit: thisMonthNet, changePercent: changePercent);
    });
  }

  // firestore_service.dart dosyasına ekle

  static const String _cards = 'cards';

  Future<void> addCard(CardModel card) async {
    try {
      final docRef = _db.collection(_cards).doc();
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
    return _db
        .collection(_cards)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map(
          (s) => s.docs.map((d) => CardModel.fromMap(d.id, d.data())).toList(),
        );
  }

  Future<void> deleteCard(String id) async {
    try {
      await _db.collection(_cards).doc(id).delete();
    } catch (e) {
      throw Exception('Kart silinemedi: $e');
    }
  }

  Stream<Map<String, double>> getExpenseByCard(TimeFilterType filter) {
    return _db.collection(_transactions).snapshots().map((s) {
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

  /// Seçili filtreye göre en yüksek gider kategorileri.
  Stream<Map<String, double>> getTopCategories(TimeFilterType filter) =>
      getExpenseByCategory(filter); // aynı mantık, alias olarak kullanılabilir
}
