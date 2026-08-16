import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';

/// Google AdMob yardımcı servisi.
///
/// Uygulama kimlikleri platform tarafında tanımlıdır
/// (AndroidManifest.xml ve Info.plist); burada yalnızca reklam birimi
/// (ad unit) ID'leri tutulur.
class AdService {
  AdService._();

  // TODO: AdMob panelinden (Uygulamalar > Reklam birimleri) birer banner
  // reklam birimi oluşturup gerçek ID'leri buraya gir ("ca-app-pub-.../...").
  // Boş bırakıldığı sürece release'te banner gösterilmez.
  static const String _androidBannerUnitId =
      'ca-app-pub-2876598261994697/5021009885';
  static const String _iosBannerUnitId =
      'ca-app-pub-2876598261994697/5699666738';

  // Google'ın resmi test banner ID'leri — debug'da her zaman bunlar kullanılır.
  static const String _testAndroidBannerUnitId =
      'ca-app-pub-3940256099942544/6300978111';
  static const String _testIosBannerUnitId =
      'ca-app-pub-3940256099942544/2934735716';

  /// Mobile Ads SDK'yı başlatır; `main()` içinde beklenmeden çağrılır.
  static Future<void> init() async {
    await MobileAds.instance.initialize();
  }

  /// Kullanılacak banner reklam birimi ID'si.
  /// Gerçek ID tanımlı değilse null döner ve banner hiç gösterilmez.
  static String? get bannerUnitId {
    if (kDebugMode) {
      return Platform.isIOS ? _testIosBannerUnitId : _testAndroidBannerUnitId;
    }
    final id = Platform.isIOS ? _iosBannerUnitId : _androidBannerUnitId;
    return id.isEmpty ? null : id;
  }
}
