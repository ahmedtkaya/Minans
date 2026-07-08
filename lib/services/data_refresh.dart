import 'package:flutter/widgets.dart';

/// Global veri değişim sinyali.
///
/// REST backend'de Firestore'un canlı `snapshots()` akışı yok; bunun yerine
/// her başarılı yazma işleminden ([FirestoreService] içinde) bu sayaç artırılır.
/// Reaktif sayfalar bu değeri dinleyip kendini yeniden çeker (re-fetch),
/// böylece işlem/varlık eklendiğinde bakiye ve listeler anında güncellenir.
final ValueNotifier<int> dataRevision = ValueNotifier<int>(0);

/// Bir yazma işlemi başarıyla tamamlandığında çağrılır.
void notifyDataChanged() => dataRevision.value++;

/// [State] sınıflarına eklendiğinde, herhangi bir veri değişiminde sayfayı
/// otomatik yeniden kurar (StreamBuilder'lar yeni akış oluşturup re-fetch eder).
///
/// Kendi `initState`/`dispose`'u olan sayfalar `super`'i çağırmalıdır.
mixin DataRefreshMixin<T extends StatefulWidget> on State<T> {
  void _onDataChanged() {
    if (mounted) setState(() {});
  }

  @override
  void initState() {
    super.initState();
    dataRevision.addListener(_onDataChanged);
  }

  @override
  void dispose() {
    dataRevision.removeListener(_onDataChanged);
    super.dispose();
  }
}

/// Stateless ağaçlarda kullanılmak üzere: veri değiştiğinde [builder]'ı
/// yeniden çalıştırır.
class RefreshOnData extends StatelessWidget {
  final WidgetBuilder builder;
  const RefreshOnData({super.key, required this.builder});

  @override
  Widget build(BuildContext context) => ValueListenableBuilder<int>(
        valueListenable: dataRevision,
        builder: (context, _, _) => builder(context),
      );
}
