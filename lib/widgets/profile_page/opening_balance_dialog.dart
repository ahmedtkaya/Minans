import 'package:flutter/material.dart';

import '../../services/data_refresh.dart';
import '../../services/net_worth_service.dart';
import '../../theme/app_colors.dart';
import '../report_page/opening_balance_prompt.dart';

/// Profil'den açılış bakiyesi düzenleme.
///
/// Kaydedince sunucu TÜM snapshot'ları siler ve backfill damgasını sıfırlar;
/// bu yüzden kullanıcı önceden uyarılır, kayıt sonrası backfill yeniden
/// tetiklenir ve yerel cache geçersiz kılınır.
class OpeningBalanceDialog extends StatelessWidget {
  const OpeningBalanceDialog({super.key});

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Dialog(
      backgroundColor: Colors.transparent,
      elevation: 0,
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: c.surface,
          borderRadius: BorderRadius.circular(AppColors.radiusL),
          border: Border.all(color: c.cardBorder),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Açılış Bakiyesi',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w700,
                color: c.textPrimary,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Alım gücü takibinin başlangıç noktası. Değiştirirsen tüm '
              'geçmiş karne yeniden hesaplanır.',
              style: TextStyle(
                fontSize: 12.5,
                height: 1.45,
                color: c.textSecondary,
              ),
            ),
            const SizedBox(height: 14),
            OpeningBalanceForm(
              submitLabel: 'Kaydet',
              onSubmit: (amount, date) async {
                final service = NetWorthService();
                await service.setOpeningBalance(amount, date);
                // Backfill'i hemen tetikle; 202 dönerse kart Raporlar'da
                // açıldığında yoklamayı kendisi sürdürür.
                await service.triggerBackfill();
                notifyDataChanged();
                if (context.mounted) {
                  Navigator.pop(context);
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text(
                        'Açılış bakiyesi kaydedildi, geçmiş yeniden hesaplanıyor.',
                      ),
                    ),
                  );
                }
              },
            ),
          ],
        ),
      ),
    );
  }
}
