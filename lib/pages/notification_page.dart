import 'package:flutter/material.dart';
import '../models/ai_insight_model.dart';
import '../services/gemini_service.dart';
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
      backgroundColor: const Color(0xFFF5F6FA),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(
            Icons.arrow_back_ios_new,
            size: 18,
            color: Colors.black87,
          ),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          'Harcama Analizi',
          style: TextStyle(
            fontSize: 17,
            fontWeight: FontWeight.w600,
            color: Colors.black87,
          ),
        ),
        centerTitle: true,
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 8),
            child: IconButton(
              icon: _loading
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Color(0xFFACCFA3),
                      ),
                    )
                  : const Icon(
                      Icons.refresh_rounded,
                      color: Color(0xFFACCFA3),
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
            const CircularProgressIndicator(
              color: Color(0xFFACCFA3),
              strokeWidth: 2,
            ),
            const SizedBox(height: 16),
            Text(
              'Harcamalarınız analiz ediliyor...',
              style: TextStyle(
                fontSize: 13,
                color: Colors.black.withOpacity(0.45),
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
                color: Colors.black.withOpacity(0.2),
              ),
              const SizedBox(height: 12),
              Text(
                'Analiz yüklenemedi',
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w500,
                  color: Colors.black.withOpacity(0.6),
                ),
              ),
              const SizedBox(height: 8),
              TextButton(
                onPressed: _load,
                child: const Text(
                  'Tekrar Dene',
                  style: TextStyle(color: Color(0xFFACCFA3)),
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
          style: TextStyle(fontSize: 13, color: Colors.black.withOpacity(0.4)),
        ),
      );
    }

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        // Bilgi satırı
        Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: Text(
            'Son 3 ay · Minans AI analizi',
            style: TextStyle(
              fontSize: 12,
              color: Colors.black.withOpacity(0.4),
            ),
          ),
        ),
        ..._insights.map((i) => InsightCard(insight: i)),
      ],
    );
  }
}
