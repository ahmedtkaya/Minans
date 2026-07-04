import 'package:flutter/material.dart';
import '../models/ai_insight_model.dart';
import '../services/gemini_service.dart';
import '../theme/app_colors.dart';
import '../widgets/common/app_ui.dart';
import '../widgets/notifications/insight_card.dart';

class NotificationsPage extends StatefulWidget {
  const NotificationsPage({super.key});

  @override
  State<NotificationsPage> createState() => _NotificationsPageState();
}

class _NotificationsPageState extends State<NotificationsPage> {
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
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: Icon(
            Icons.arrow_back_ios_new,
            size: 18,
            color: context.colors.textPrimary,
          ),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          'AI Analiz',
          style: TextStyle(
            fontSize: 17,
            fontWeight: FontWeight.w700,
            color: context.colors.textPrimary,
          ),
        ),
        centerTitle: false,
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 8),
            child: IconButton(
              icon: _loading
                  ? SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: context.colors.accent,
                      ),
                    )
                  : Icon(
                      Icons.refresh_rounded,
                      color: context.colors.accent,
                      size: 22,
                    ),
              onPressed: _loading ? null : _refresh,
            ),
          ),
        ],
      ),
      body: _buildBody(),
    );
  }

  Widget _buildBody() {
    if (_loading && _insights.isEmpty) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            CircularProgressIndicator(
              color: context.colors.accent,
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
      return Center(
        child: Padding(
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
                child: Text(
                  'Tekrar Dene',
                  style: TextStyle(color: context.colors.accent),
                ),
              ),
            ],
          ),
        ),
      );
    }

    if (_insights.isEmpty) {
      return Center(
        child: Text(
          'Henüz yeterli veri yok.',
          style: TextStyle(fontSize: 13, color: context.colors.textSecondary),
        ),
      );
    }

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        _aiBanner(),
        const SizedBox(height: 4),
        const SectionHeader(title: 'Öngörüler'),
        ..._insights.map((i) => InsightCard(insight: i)),
      ],
    );
  }

  Widget _aiBanner() {
    final c = context.colors;
    return HeroCard(
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.auto_awesome, size: 19),
              const SizedBox(width: 8),
              const Expanded(
                child: Text(
                  'Minans AI',
                  style: TextStyle(fontSize: 14.5, fontWeight: FontWeight.w700),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: c.onHero.withValues(alpha: 0.16),
                  borderRadius: BorderRadius.circular(999),
                ),
                child: const Text(
                  'YENİ',
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0.5,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            'Son 3 ayın harcama alışkanlıklarını analiz ettim. Aşağıdaki öngörüler bugünkü verilerine göre hazırlandı.',
            style: TextStyle(
              fontSize: 13,
              height: 1.6,
              color: c.onHero.withValues(alpha: 0.92),
            ),
          ),
        ],
      ),
    );
  }
}
