/// Backend hata formatını temsil eden istisna.
///
/// Sunucu tüm hataları şu şekilde döner:
/// `{ "error": { "code": "...", "message": "Türkçe mesaj" } }`
/// - [code]  : makine-okur (switch/case için)
/// - [message]: doğrudan kullanıcıya gösterilebilir Türkçe metin
class ApiException implements Exception {
  final int statusCode;
  final String code;
  final String message;

  ApiException(this.statusCode, this.code, this.message);

  factory ApiException.fromResponse(int status, Map<String, dynamic> body) {
    final err = body['error'] as Map<String, dynamic>?;
    return ApiException(
      status,
      err?['code']?.toString() ?? '$status',
      err?['message']?.toString() ?? 'Bilinmeyen hata',
    );
  }

  @override
  String toString() => message;
}
