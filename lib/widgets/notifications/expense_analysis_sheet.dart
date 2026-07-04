import 'package:flutter/material.dart';
import '../../models/ai_insight_model.dart';
import '../../services/gemini_service.dart';
import '../../theme/app_colors.dart';
import 'insight_card.dart';

class ExpenseAnalysisSheet extends StatefulWidget {
  final ScrollController scrollController;

  const ExpenseAnalysisSheet({super.key, required this.scrollController});

  /// Harcama analizini yarım modal (bottom sheet) olarak açar.
  /// Yukarı sürüklenerek büyütülebilir, aşağı çekilerek kapatılır.
  static Future<void> show(BuildContext context) {
    return showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => DraggableScrollableSheet(
        initialChildSize: 0.55,
        minChildSize: 0.35,
        maxChildSize: 0.92,
        expand: false,
        builder: (_, controller) =>
            ExpenseAnalysisSheet(scrollController: controller),
      ),
    );
  }

  @override
  State<ExpenseAnalysisSheet> createState() => _ExpenseAnalysisSheetState();
}

class _ExpenseAnalysisSheetState extends State<ExpenseAnalysisSheet> {
  final _gemini = GroqService();
  List<AiInsight> _insights = [];
  bool _loading = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final insights = await _gemini.analyzeExpenses();
      if (mounted)
        setState(() {
          _insights = insights;
          _loading = false;
        });
    } catch (e) {
      if (mounted)
        setState(() {
          _error = e.toString();
          _loading = false;
        });
    }
  }

  /// Yenile butonu: günlük limit nedeniyle sonuç önbellekten geldiyse
  /// kullanıcıyı bilgilendirir (yeni API çağrısı yapılmaz).
  Future<void> _refresh() async {
    await _load();
    if (!mounted) return;
    if (_gemini.lastResultFromCache) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Günlük analiz hakkınızı kullandınız. Yeni analiz için yarın tekrar deneyin.',
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: context.colors.surface,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
      ),
      child: Column(
        children: [
          const SizedBox(height: 10),

          // Sürükleme tutamacı
          Container(
            width: 40,
            height: 4,
            decoration: BoxDecoration(
              color: context.colors.cardBorder,
              borderRadius: BorderRadius.circular(2),
            ),
          ),

          // BAŞLIK
          Padding(
            padding: const EdgeInsets.fromLTRB(8, 6, 8, 0),
            child: Row(
              children: [
                const SizedBox(width: 48), // sağdaki butonla simetri
                Expanded(
                  child: Text(
                    'Harcama Analizi',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.w600,
                      color: context.colors.textPrimary,
                    ),
                  ),
                ),
                IconButton(
                  icon: _loading
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: AppColors.accent,
                          ),
                        )
                      : const Icon(
                          Icons.refresh_rounded,
                          color: AppColors.accent,
                          size: 22,
                        ),
                  onPressed: _loading ? null : _refresh,
                ),
              ],
            ),
          ),

          Expanded(child: _buildBody()),
        ],
      ),
    );
  }

  Widget _buildBody() {
    if (_loading && _insights.isEmpty) {
      return _centeredState(
        Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const CircularProgressIndicator(
              color: AppColors.accent,
              strokeWidth: 2,
            ),
            const SizedBox(height: 16),
            Text(
              'Harcamalarınız analiz ediliyor...',
              style: TextStyle(
                fontSize: 13,
                color: context.colors.textSecondary,
              ),
            ),
          ],
        ),
      );
    }

    if (_error != null) {
      return _centeredState(
        Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.wifi_off_rounded,
                size: 40,
                color: context.colors.textTertiary,
              ),
              const SizedBox(height: 12),
              Text(
                'Analiz yüklenemedi',
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w500,
                  color: context.colors.textSecondary,
                ),
              ),
              const SizedBox(height: 8),
              TextButton(
                onPressed: _load,
                child: const Text(
                  'Tekrar Dene',
                  style: TextStyle(color: AppColors.accent),
                ),
              ),
            ],
          ),
        ),
      );
    }

    if (_insights.isEmpty) {
      return _centeredState(
        Text(
          'Henüz yeterli veri yok.',
          style: TextStyle(fontSize: 13, color: context.colors.textSecondary),
        ),
      );
    }

    return ListView(
      controller: widget.scrollController,
      padding: const EdgeInsets.all(16),
      children: [
        // Bilgi satırı
        Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: Text(
            'Son 3 ay · Minans AI analizi',
            style: TextStyle(
              fontSize: 12,
              color: context.colors.textSecondary,
            ),
          ),
        ),
        ..._insights.map((i) => InsightCard(insight: i)),
      ],
    );
  }

  /// Ortalanmış durum ekranlarını scrollController'a bağlar ki
  /// içerik boşken de sheet sürüklenerek büyütülüp kapatılabilsin.
  Widget _centeredState(Widget child) {
    return CustomScrollView(
      controller: widget.scrollController,
      slivers: [
        SliverFillRemaining(
          hasScrollBody: false,
          child: Center(child: child),
        ),
      ],
    );
  }
}
