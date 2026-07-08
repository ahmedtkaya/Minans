import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:onesignal_flutter/onesignal_flutter.dart';
import 'package:timezone/data/latest_all.dart' as tz_data;
import 'package:timezone/timezone.dart' as tz;

import '../models/transaction_model.dart';
import 'push_service.dart';

/// Bildirim entegrasyonu.
///
/// İki kanal kullanır:
/// - **OneSignal** (push): kullanıcıya panelden zamanlanan genel kampanyalar.
/// - **Yerel bildirim** (flutter_local_notifications): o gün hiç harcama
///   girilmemişse akşam 22:00'da düşen "Bugün harcama yok" hatırlatması.
///   Bu koşullu olduğu için cihazda planlanır; o gün bir harcama girilince
///   ilgili gün iptal edilir.
class NotificationService {
  static const String _appId = 'c7518317-d077-44e6-900c-c3cb64a6133b';

  static final FlutterLocalNotificationsPlugin _local =
      FlutterLocalNotificationsPlugin();

  // ─── "Harcama yok" hatırlatması ─────────────────────────────────────────
  static const String _channelId = 'daily_no_spend';
  static const String _channelName = 'Günlük Hatırlatma';
  static const String _reminderTitle = 'Bravooo🎉🎉';
  static const String _reminderBody =
      'Bugün hiç harcama yapmadın, bravo. yoksa ben mi bilmiyorum!😁';
  static const int _reminderHour = 22; // 22:00 (test için 11 yap)
  static const int _reminderMinute = 0; // test için 20 yap → 11:20
  static const int _lookAheadDays = 7; // önümüzdeki 7 gün için planla
  static const int _baseId = 7001; // id aralığı: 7001..7007

  /// Uygulama açılışında bir kez çağrılır (main.dart).
  /// OneSignal'ı, saat dilimini ve yerel bildirim eklentisini başlatır.
  static Future<void> init() async {
    OneSignal.initialize(_appId);
    // Android 13+ ve iOS için çalışma anında bildirim izni iste.
    await OneSignal.Notifications.requestPermission(true);

    // Saat dilimi veritabanını yükle ve cihazın yerel saat dilimini ayarla.
    tz_data.initializeTimeZones();
    try {
      final localTz = await FlutterTimezone.getLocalTimezone();
      tz.setLocalLocation(tz.getLocation(localTz));
    } catch (_) {
      // Saat dilimi alınamazsa UTC ile devam et (zamanlama yine de çalışır).
    }

    // Bildirim izni OneSignal tarafından zaten istendiği için iOS'ta tekrar
    // sorma; Android ikonu mevcut launcher ikonudur.
    const initSettings = InitializationSettings(
      android: AndroidInitializationSettings('@mipmap/ic_launcher'),
      iOS: DarwinInitializationSettings(
        requestAlertPermission: false,
        requestBadgePermission: false,
        requestSoundPermission: false,
      ),
    );
    await _local.initialize(initSettings);

    // Android bildirim kanalını oluştur.
    await _local
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >()
        ?.createNotificationChannel(
          const AndroidNotificationChannel(
            _channelId,
            _channelName,
            description: 'Harcama yapılmayan günlerde akşam hatırlatması',
            importance: Importance.defaultImportance,
          ),
        );
  }

  /// Kullanıcı giriş yaptığında OneSignal aboneliğini backend kullanıcı
  /// id'sine bağlar ve player id'yi backend'e bildirir.
  static Future<void> login(String uid) async {
    OneSignal.login(uid);
    await _syncSubscription(subscribe: true);
  }

  /// Çıkış yapıldığında backend aboneliğini çözer, OneSignal bağlantısını
  /// koparır ve bekleyen yerel hatırlatmaları iptal eder.
  static Future<void> logout() async {
    await _syncSubscription(subscribe: false);
    OneSignal.logout();
    await cancelNoSpendReminders();
  }

  /// OneSignal player id'sini backend'e abone/aboneliği çöz olarak bildirir.
  /// Player id henüz hazır değilse sessizce atlanır (best-effort).
  static Future<void> _syncSubscription({required bool subscribe}) async {
    try {
      final playerId = OneSignal.User.pushSubscription.id;
      if (playerId == null || playerId.isEmpty) return;
      final push = PushService();
      if (subscribe) {
        await push.subscribe(playerId);
      } else {
        await push.unsubscribe(playerId);
      }
    } catch (_) {
      // Bildirim aboneliği kritik değil; hata oturumu etkilemesin.
    }
  }

  // ─── "Harcama yok" hatırlatması: planla / iptal ─────────────────────────

  /// Transaction listesine göre önümüzdeki [_lookAheadDays] gün için 22:00
  /// hatırlatmalarını senkronlar. O gün bir harcama varsa o günün bildirimi
  /// iptal edilir; yoksa (ve zaman henüz geçmemişse) planlanır.
  ///
  /// Reaktiftir: transaction stream her güncellendiğinde çağrılması yeterlidir
  /// (ekleme/silme/düzenleme otomatik senkronlanır).
  static Future<void> syncNoSpendReminders(List<TransactionModel> txs) async {
    final now = tz.TZDateTime.now(tz.local);

    for (var offset = 0; offset < _lookAheadDays; offset++) {
      final id = _baseId + offset;
      final day = now.add(Duration(days: offset));
      final scheduled = tz.TZDateTime(
        tz.local,
        day.year,
        day.month,
        day.day,
        _reminderHour,
        _reminderMinute,
      );

      // O gün harcama varsa ya da hedef saat geçmişse: iptal et.
      if (_hasExpenseOn(txs, day) || !scheduled.isAfter(now)) {
        await _local.cancel(id);
        continue;
      }

      await _local.zonedSchedule(
        id,
        _reminderTitle,
        _reminderBody,
        scheduled,
        const NotificationDetails(
          android: AndroidNotificationDetails(
            _channelId,
            _channelName,
            channelDescription:
                'Harcama yapılmayan günlerde akşam hatırlatması',
            importance: Importance.defaultImportance,
            priority: Priority.defaultPriority,
          ),
          iOS: DarwinNotificationDetails(),
        ),
        // Saat hassasiyeti gerektirmiyor; exact-alarm izni gerekmemesi için
        // inexact zamanlama kullanılır (~22:00, birkaç dk sapma olabilir).
        androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
      );
    }
  }

  /// Tüm "harcama yok" hatırlatmalarını iptal eder (çıkışta kullanılır).
  static Future<void> cancelNoSpendReminders() async {
    for (var offset = 0; offset < _lookAheadDays; offset++) {
      await _local.cancel(_baseId + offset);
    }
  }

  /// [txs] içinde, [day] takvim gününe ait en az bir harcama (expense) var mı?
  static bool _hasExpenseOn(List<TransactionModel> txs, DateTime day) {
    return txs.any(
      (tx) =>
          tx.type.toLowerCase() == 'expense' &&
          tx.date.year == day.year &&
          tx.date.month == day.month &&
          tx.date.day == day.day,
    );
  }
}
