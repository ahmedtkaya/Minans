/// Alım gücü karnesindeki birim segmentleri (TL / Dolar / gram altın).
///
/// API yanıtlarındaki anahtarlar `try | usd | gold`'dur; `try` Dart'ta
/// ayrılmış sözcük olduğu için TL üyesi `tl` olarak adlandırıldı
/// (eşleme: `PurchasingPowerUnitExtension.apiKey`).
enum PurchasingPowerUnit { tl, usd, gold }
