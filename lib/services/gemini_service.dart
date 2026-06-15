import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../models/ai_insight_model.dart';

class GroqService {
  static const _apiKey =
      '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';

  final _db = FirebaseFirestore.instance;
  final _fba = FirebaseAuth.instance;

  String get _uid => _fba.currentUser!.uid;

  CollectionReference<Map<String, dynamic>> _col(String name) =>
      _db.collection('users').doc(_uid).collection(name);

  /// Son üretilen analizin tutulduğu doküman.
  DocumentReference<Map<String, dynamic>> get _insightsDoc =>
      _col('ai_insights').doc('latest');

  /// En son [analyzeExpenses] çağrısının sonucu önbellekten mi geldi?
  /// UI'da "günlük limit" bilgilendirmesi için kullanılır.
  bool lastResultFromCache = false;

  String get _todayKey {
    final n = DateTime.now();
    return '${n.year}-'
        '${n.month.toString().padLeft(2, '0')}-'
        '${n.day.toString().padLeft(2, '0')}';
  }

  // ─────────────────────────────────────────────
  // Günlük analiz önbelleği (kullanıcı başı günde 1)
  // ─────────────────────────────────────────────

  /// Bugün üretilmiş bir analiz varsa döner, yoksa null.
  Future<List<AiInsight>?> _cachedTodayInsights() async {
    final doc = await _insightsDoc.get();
    final data = doc.data();
    if (data == null || data['dateKey'] != _todayKey) return null;

    final list = (data['insights'] as List<dynamic>? ?? []);
    return list
        .map((e) => AiInsight.fromMap(Map<String, dynamic>.from(e as Map)))
        .toList();
  }

  Future<void> _saveInsights(List<AiInsight> insights) async {
    await _insightsDoc.set({
      'dateKey': _todayKey,
      'generatedAt': FieldValue.serverTimestamp(),
      'insights': insights.map((e) => e.toMap()).toList(),
    });
  }

  // ─────────────────────────────────────────────
  // Son 3 ay verisi
  // ─────────────────────────────────────────────

  Future<Map<String, dynamic>> _fetchLast3Months() async {
    final now = DateTime.now();
    final start = DateTime(now.year, now.month - 2, 1);

    final snap = await _col(
      'transactions',
    ).where('date', isGreaterThan: Timestamp.fromDate(start)).get();

    final txs = snap.docs.map((d) => d.data()).toList();

    final Map<String, Map<String, double>> monthly = {};
    final Map<String, double> categoryTotals = {};

    for (final tx in txs) {
      final date = (tx['date'] as Timestamp).toDate();

      final monthKey = '${date.year}-${date.month.toString().padLeft(2, '0')}';

      final amount = (tx['amount'] as num).toDouble();

      final type = tx['type'] as String;

      final category = tx['category'] as String? ?? 'other';

      monthly[monthKey] ??= {'income': 0, 'expense': 0};

      monthly[monthKey]![type] = (monthly[monthKey]![type] ?? 0) + amount;

      if (type == 'expense') {
        categoryTotals[category] = (categoryTotals[category] ?? 0) + amount;
      }
    }

    return {
      'monthly': monthly,
      'categoryTotals': categoryTotals,
      'transactionCount': txs.length,
    };
  }

  // ─────────────────────────────────────────────
  // GROQ ANALYZE
  // ─────────────────────────────────────────────

  Future<List<AiInsight>> analyzeExpenses() async {
    try {
      // Günlük limit: kullanıcı başına günde 1 analiz.
      // Bugün üretilmiş bir analiz varsa API'ye gitme, Firestore'dan oku.
      final cached = await _cachedTodayInsights();
      if (cached != null) {
        lastResultFromCache = true;
        return cached;
      }
      lastResultFromCache = false;

      final data = await _fetchLast3Months();

      // Hiç işlem yoksa (yeni hesap) API'ye gitme →
      // boş liste UI'da "Henüz yeterli veri yok" olarak gösterilir
      if ((data['transactionCount'] as int) == 0) return [];

      final prompt =
          '''
Sen uzman bir kişisel finans analiz asistanısın.

Görevin:
Kullanıcının son 3 aylık gelir ve gider verilerini analiz ederek anlamlı, profesyonel ve kullanıcıya gerçekten fayda sağlayacak finansal içgörüler üretmek.

KURALLAR:

1. SADECE TÜRKÇE YAZ.
- İngilizce kelime kullanma.
- Finansal terimler dahil mümkün olduğunca Türkçe kullan.
- Başlıklar tamamen Türkçe olmalı.

2. YAZIM KURALLARI:
- Cümleler düzgün ve doğal Türkçe olmalı.
- Gereksiz uzun cümle kurma.
- Noktalama işaretlerini doğru kullan.
- Emojİ kullanma.
- Büyük/küçük harf kurallarına dikkat et.
- Kullanıcıya profesyonel ama samimi hitap et.
- Robotik veya mekanik görünme.

3. ANALİZ KALİTESİ:
- Gerçek finans uzmanı gibi davran.
- Veriler arasında ilişki kur.
- Aylık değişimleri incele.
- Harcama artışlarını tespit et.
- Tasarruf fırsatlarını belirle.
- Pozitif gelişmeleri de mutlaka belirt.
- Gereksiz genel tavsiye verme.
- Veride rakam varsa mutlaka rakam kullan.
- İçgörüler veri odaklı olsun.

4. TYPE DAĞILIMI:
Mümkün olduğunca aşağıdaki tüm type değerlerinden üret:
- warning
- suggestion
- positive
- trend

En az:
- 1 warning
- 1 suggestion
- 1 positive
- 1 trend

üretmeye çalış.

5. BAŞLIK KURALLARI:
- Maksimum 8 kelime.
- Kısa ve dikkat çekici olsun.
- Tamamen Türkçe olsun.

6. BODY KURALLARI:
- En fazla 2 cümle.
- Sayısal veri varsa kullan.
- Sayısal verilerde küsürat kullanma.
- Net ve anlaşılır ol.
- Genel geçer finans tavsiyesi verme.
- Kullanıcının kendi verisini yorumla.

7. ÇIKTI FORMATI:
SADECE JSON ARRAY DÖNDÜR.
Başka hiçbir açıklama yazma.
Markdown kullanma.
Kod bloğu kullanma.
```json yazma.

FORMAT:

[
  {
    "type": "warning",
    "title": "Başlık",
    "body": "Açıklama"
  }
]

TYPE AÇIKLAMALARI:

- warning:
Dikkat edilmesi gereken risk, hızlı artış veya olumsuz durum.

- suggestion:
Tasarruf veya bütçe iyileştirme önerisi.

- positive:
İyi giden finansal davranış veya olumlu gelişme.

- trend:
İlginç değişim, düzen veya harcama paterni.

VERİ:

${jsonEncode(data)}
''';

      final response = await http.post(
        Uri.parse('https://api.groq.com/openai/v1/chat/completions'),
        headers: {
          'Authorization': 'Bearer $_apiKey',
          'Content-Type': 'application/json',
        },
        body: jsonEncode({
          "model": "llama-3.3-70b-versatile",
          "messages": [
            {"role": "user", "content": prompt},
          ],
          "temperature": 0.7,
        }),
      );

      if (response.statusCode != 200) {
        throw Exception(response.body);
      }

      final decoded = jsonDecode(response.body);

      final text = decoded['choices'][0]['message']['content'];

      final jsonStr = text
          .replaceAll('```json', '')
          .replaceAll('```', '')
          .trim();

      final List<dynamic> parsed = jsonDecode(jsonStr);

      final insights = parsed.map((item) {
        final typeStr = item['type'] as String;

        final type = InsightType.values.firstWhere(
          (t) => t.name == typeStr,
          orElse: () => InsightType.trend,
        );

        return AiInsight(type: type, title: item['title'], body: item['body']);
      }).toList();

      // Başarılı analizi kaydet → aynı gün tekrar API'ye gidilmez.
      await _saveInsights(insights);

      return insights;
    } catch (e) {
      print(e);
      rethrow;
    }
  }
}
