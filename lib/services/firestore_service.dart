import '../models/asset_model.dart';
import '../models/enums/time_filter_enum.dart';
import '../models/transaction_model.dart';
import '../models/goal_model.dart';
import '../models/card_model.dart';
import '../models/recurring_payment_model.dart';
import 'api_client.dart';
import 'data_refresh.dart';

/// Tüm veri erişimi (Firestore yerine REST backend).
///
/// UI katmanı `StreamBuilder` kullanmaya devam edebilsin diye eski akış
/// imzaları korunur; her `Stream` tek seferlik `Stream.fromFuture` ile
/// bir REST `GET` yayınlar. Yeni kayıt sonrası ilgili `StreamBuilder`
/// yeniden kurulduğunda (setState / sayfa yenileme) veri tazelenir.
class FirestoreService {
  final _api = ApiClient();

  // ─── Helpers ──────────────────────────────────────────────────────────────

  String _filterName(TimeFilterType filter) => filter.name; // today/week/month/year

  double _num(dynamic v) => (v as num?)?.toDouble() ?? 0.0;

  Map<String, double> _numMap(dynamic data) {
    if (data is! Map) return {};
    return data.map((k, v) => MapEntry(k.toString(), _num(v)));
  }

  // ─── Transactions ──────────────────────────────────────────────────────────

  Future<void> addTransaction(TransactionModel tx) async {
    await _api.post('/api/transactions', body: tx.toCreateJson());
    notifyDataChanged();
  }

  Stream<List<TransactionModel>> watchTransactions() {
    return Stream.fromFuture(_fetchTransactions());
  }

  Future<List<TransactionModel>> _fetchTransactions() async {
    final data = await _api.get('/api/transactions', query: {'limit': 200});
    final list = (data as List)
        .map((e) => TransactionModel.fromJson(e as Map<String, dynamic>))
        .toList();
    // En yeni işlem üstte olacak şekilde sırala (sunucu sırasından bağımsız).
    list.sort((a, b) => b.date.compareTo(a.date));
    return list;
  }

  Future<void> deleteTransaction(String id) async {
    await _api.delete('/api/transactions/$id');
    notifyDataChanged();
  }

  // ─── Goals ────────────────────────────────────────────────────────────────

  Future<void> addGoal(GoalModel goal) async {
    await _api.post('/api/goals', body: goal.toCreateJson());
    notifyDataChanged();
  }

  Stream<List<GoalModel>> watchGoals() {
    return Stream.fromFuture(_fetchGoals());
  }

  Future<List<GoalModel>> _fetchGoals() async {
    final data = await _api.get('/api/goals');
    return (data as List)
        .map((e) => GoalModel.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<void> deleteGoal(String id) async {
    await _api.delete('/api/goals/$id');
    notifyDataChanged();
  }

  /// Hedefe para ekler (`POST /api/goals/:id/contributions`).
  Future<void> addGoalContribution(String goalId, double amount,
      {String? note}) async {
    await _api.post('/api/goals/$goalId/contributions', body: {
      'amount': amount,
      if (note != null && note.trim().isNotEmpty) 'note': note.trim(),
    });
    notifyDataChanged();
  }

  // ─── Balance / Stats ──────────────────────────────────────────────────────

  Stream<double> getTotalBalance() {
    return Stream.fromFuture(
      _api.get('/api/stats/balance').then((d) => _num(d['balance'])),
    );
  }

  Stream<double> getMonthlyChangePercent() {
    return Stream.fromFuture(
      _api
          .get('/api/stats/monthly-change')
          .then((d) => _num(d['changePercent'])),
    );
  }

  Stream<double> getFilteredBalance(TimeFilterType filter) {
    return Stream.fromFuture(
      _api
          .get('/api/stats/balance', query: {'filter': _filterName(filter)})
          .then((d) => _num(d['balance'])),
    );
  }

  Stream<Map<String, double>> getIncomeExpense(TimeFilterType filter) {
    return Stream.fromFuture(
      _api.get('/api/stats/income-expense',
          query: {'filter': _filterName(filter)}).then(
        (d) => {'income': _num(d['income']), 'expense': _num(d['expense'])},
      ),
    );
  }

  Stream<Map<String, double>> getExpenseByCategory(TimeFilterType filter) {
    return Stream.fromFuture(
      _api
          .get('/api/stats/expense-by-category',
              query: {'filter': _filterName(filter)})
          .then(_numMap),
    );
  }

  Stream<Map<String, double>> getExpenseByCard(TimeFilterType filter) {
    return Stream.fromFuture(
      _api
          .get('/api/stats/expense-by-card',
              query: {'filter': _filterName(filter)})
          .then(_numMap),
    );
  }

  // ─── Report ───────────────────────────────────────────────────────────────

  Stream<double> getTotalExpense(TimeFilterType filter) {
    return Stream.fromFuture(
      _api
          .get('/api/stats/total-expense',
              query: {'filter': _filterName(filter)})
          .then((d) => _num(d['totalExpense'])),
    );
  }

  Stream<List<double>> getExpenseTrend(TimeFilterType filter) {
    return Stream.fromFuture(
      _api
          .get('/api/stats/expense-trend',
              query: {'filter': _filterName(filter)})
          .then((d) =>
              (d['buckets'] as List).map((e) => _num(e)).toList()),
    );
  }

  Stream<Map<String, double>> getTopCategories(TimeFilterType filter) =>
      getExpenseByCategory(filter);

  // ─── Assets ───────────────────────────────────────────────────────────────

  Future<void> addAsset(AssetModel asset) async {
    await _api.post('/api/assets', body: asset.toCreateJson());
    notifyDataChanged();
  }

  Stream<List<AssetModel>> getAssets() {
    return Stream.fromFuture(_fetchAssets());
  }

  Future<List<AssetModel>> _fetchAssets() async {
    final data = await _api.get('/api/assets');
    final list = (data as List)
        .map((e) => AssetModel.fromJson(e as Map<String, dynamic>))
        .toList();
    list.sort((a, b) => b.date.compareTo(a.date));
    return list;
  }

  Stream<double> getTotalAssetValue() {
    return Stream.fromFuture(
      _api
          .get('/api/assets/total-value')
          .then((d) => _num(d['totalValue'])),
    );
  }

  /// FIFO satış — gelir işlemini SUNUCU oluşturur (istemci ayrıca eklemez).
  Future<void> sellAsset({
    required String type,
    required double sellQuantity,
    required double sellPrice,
  }) async {
    await _api.post('/api/assets/sell', body: {
      'type': type,
      'sellQuantity': sellQuantity,
      'sellPrice': sellPrice,
    });
    notifyDataChanged();
  }

  Stream<({double monthlyProfit, double changePercent})>
      getMonthlyAssetStats() {
    return Stream.fromFuture(
      _api.get('/api/assets/monthly-stats').then(
            (d) => (
              monthlyProfit: _num(d['monthlyProfit']),
              changePercent: _num(d['changePercent']),
            ),
          ),
    );
  }

  // ─── Cards ────────────────────────────────────────────────────────────────

  Future<void> addCard(CardModel card) async {
    await _api.post('/api/cards', body: card.toCreateJson());
    notifyDataChanged();
  }

  Stream<List<CardModel>> getCards() {
    return Stream.fromFuture(_fetchCards());
  }

  Future<List<CardModel>> _fetchCards() async {
    final data = await _api.get('/api/cards');
    return (data as List)
        .map((e) => CardModel.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<void> deleteCard(String id) async {
    await _api.delete('/api/cards/$id');
    notifyDataChanged();
  }

  // ─── Sabit Ödemeler ───────────────────────────────────────────────────────

  Future<void> addRecurringPayment(RecurringPaymentModel payment) async {
    await _api.post('/api/recurring-payments', body: payment.toCreateJson());
    notifyDataChanged();
  }

  Stream<List<RecurringPaymentModel>> watchRecurringPayments() {
    return Stream.fromFuture(_fetchRecurringPayments());
  }

  Future<List<RecurringPaymentModel>> _fetchRecurringPayments() async {
    final data = await _api.get('/api/recurring-payments');
    return (data as List)
        .map((e) => RecurringPaymentModel.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<void> deleteRecurringPayment(String id) async {
    await _api.delete('/api/recurring-payments/$id');
    notifyDataChanged();
  }
}
