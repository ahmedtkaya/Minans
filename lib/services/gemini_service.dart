import '../models/ai_insight_model.dart';
import 'api_client.dart';

/// AI harcama içgörüleri (Groq anahtarı artık backend'de).
///
/// Sınıf adı UI çağrılarıyla uyumlu kalması için `GroqService` olarak korundu.
/// Kural: kullanıcı başına günde 1 analiz — aynı gün tekrar istenirse sunucu
/// önbellekten döner (`fromCache: true`).
class GroqService {
  final _api = ApiClient();

  /// En son çağrının sonucu önbellekten mi geldi?
  /// UI'da "günlük limit" bilgilendirmesi için kullanılır.
  bool lastResultFromCache = false;

  /// POST /api/insights/analyze — analiz üretir ya da günlük önbellekten döner.
  Future<List<AiInsight>> analyzeExpenses() async {
    final data = await _api.post('/api/insights/analyze');
    lastResultFromCache = data['fromCache'] == true;
    final list = (data['insights'] as List<dynamic>? ?? []);
    return list
        .map((e) => AiInsight.fromMap(Map<String, dynamic>.from(e as Map)))
        .toList();
  }

  /// GET /api/insights — bugünün analizini (varsa) getirir.
  Future<List<AiInsight>> todayInsights() async {
    final data = await _api.get('/api/insights');
    lastResultFromCache = data['fromCache'] == true;
    final list = (data['insights'] as List<dynamic>? ?? []);
    return list
        .map((e) => AiInsight.fromMap(Map<String, dynamic>.from(e as Map)))
        .toList();
  }
}
