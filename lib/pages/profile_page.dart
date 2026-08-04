import 'package:app_settings/app_settings.dart';
import 'package:flutter/material.dart';
import '../services/auth_service.dart';
import '../services/notification_service.dart';
import '../services/theme_service.dart';
import '../theme/app_colors.dart';
import '../models/user_model.dart';
import '../widgets/common/app_ui.dart';
import '../widgets/profile_page/delete_account_dialog.dart';
import '../widgets/profile_page/opening_balance_dialog.dart';
import 'add_goal_page.dart';
import 'auth/login_page.dart';
import 'cards_page.dart';
import 'recurring_payments_page.dart';

class ProfilePage extends StatelessWidget {
  const ProfilePage({super.key});

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.only(bottom: 40),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              PageHeader(
                title: 'Profil',
                actions: [
                  IconButton(
                    onPressed: () => _confirmSignOut(context),
                    icon: Icon(Icons.logout_rounded, color: c.expense),
                    tooltip: 'Çıkış Yap',
                  ),
                ],
              ),

              // Profil kartı
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: FutureBuilder<UserModel?>(
                  future: AuthService().getCurrentUserModel(),
                  builder: (context, snapshot) {
                    final name =
                        snapshot.data?.fullName ??
                        AuthService.currentUser?.fullName ??
                        'Kullanıcı';
                    final email =
                        snapshot.data?.email ??
                        AuthService.currentUser?.email ??
                        '';
                    return AppCard(
                      radius: AppColors.radiusL,
                      child: Row(
                        children: [
                          Container(
                            width: 54,
                            height: 54,
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: c.accentSoft,
                            ),
                            child: Text(
                              _initials(name),
                              style: TextStyle(
                                fontSize: 20,
                                fontWeight: FontWeight.w700,
                                color: c.onAccentSoft,
                              ),
                            ),
                          ),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  name,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    fontSize: 16.5,
                                    fontWeight: FontWeight.w700,
                                    color: c.textPrimary,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  email,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    fontSize: 12.5,
                                    color: c.textTertiary,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                ),
              ),

              const _SectionLabel('GÖRÜNÜM'),
              _MenuCard(children: const [_DarkModeItem()]),

              const _SectionLabel('BİLDİRİMLER'),
              _MenuCard(children: const [_NotificationsItem()]),

              const _SectionLabel('HESAP'),
              _MenuCard(
                children: [
                  _MenuItem(
                    icon: Icons.credit_card_outlined,
                    label: 'Kartlarım',
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => const CardsPage()),
                    ),
                  ),
                  _Divider(),
                  _MenuItem(
                    icon: Icons.repeat_rounded,
                    label: 'Sabit Ödemeler',
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const RecurringPaymentsPage(),
                      ),
                    ),
                  ),
                  _Divider(),
                  _MenuItem(
                    icon: Icons.flag_outlined,
                    label: 'Hedef Ekle',
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => const AddGoalPage()),
                    ),
                  ),
                  _Divider(),
                  _MenuItem(
                    icon: Icons.account_balance_wallet_outlined,
                    label: 'Açılış Bakiyesi',
                    onTap: () => showDialog(
                      context: context,
                      barrierColor: Colors.black.withValues(alpha: 0.4),
                      builder: (_) => const OpeningBalanceDialog(),
                    ),
                  ),
                ],
              ),

              const _SectionLabel('TEHLİKELİ BÖLGE'),
              _MenuCard(
                children: [
                  _MenuItem(
                    icon: Icons.delete_forever_outlined,
                    label: 'Hesabı Sil',
                    color: c.expense,
                    onTap: () => showDialog(
                      context: context,
                      barrierColor: Colors.black.withValues(alpha: 0.4),
                      builder: (_) => const DeleteAccountDialog(),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 22),
              Center(
                child: Text(
                  'Minans v2.0',
                  style: TextStyle(fontSize: 11.5, color: c.textTertiary),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _confirmSignOut(BuildContext context) {
    final c = context.colors;
    showDialog(
      context: context,
      barrierColor: Colors.black.withValues(alpha: 0.4),
      builder: (dialogContext) => Dialog(
        backgroundColor: Colors.transparent,
        elevation: 0,
        child: Container(
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: c.surface,
            borderRadius: BorderRadius.circular(AppColors.radiusL),
            border: Border.all(color: c.cardBorder),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 56,
                height: 56,
                decoration: BoxDecoration(
                  color: c.expense.withValues(alpha: 0.12),
                  shape: BoxShape.circle,
                ),
                child: Icon(Icons.logout_rounded, size: 26, color: c.expense),
              ),
              const SizedBox(height: 16),
              Text(
                'Çıkış Yap',
                style: TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.w700,
                  color: c.textPrimary,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Hesabından çıkmak istediğine\nemin misin?',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 14,
                  height: 1.5,
                  color: c.textSecondary,
                ),
              ),
              const SizedBox(height: 24),
              Row(
                children: [
                  Expanded(
                    child: GestureDetector(
                      onTap: () => Navigator.pop(dialogContext),
                      child: Container(
                        padding: const EdgeInsets.symmetric(vertical: 13),
                        decoration: BoxDecoration(
                          color: c.surfaceVariant,
                          borderRadius: BorderRadius.circular(
                            AppColors.radiusM,
                          ),
                          border: Border.all(color: c.cardBorder),
                        ),
                        child: Center(
                          child: Text(
                            'İptal',
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                              color: c.textPrimary,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: GestureDetector(
                      onTap: () async {
                        Navigator.pop(dialogContext);
                        await AuthService().signOut();
                        if (context.mounted) {
                          Navigator.of(context).pushAndRemoveUntil(
                            MaterialPageRoute(
                              builder: (_) => const LoginPage(),
                            ),
                            (route) => false,
                          );
                        }
                      },
                      child: Container(
                        padding: const EdgeInsets.symmetric(vertical: 13),
                        decoration: BoxDecoration(
                          color: c.expense,
                          borderRadius: BorderRadius.circular(
                            AppColors.radiusM,
                          ),
                        ),
                        child: const Center(
                          child: Text(
                            'Çıkış Yap',
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w700,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  String _initials(String name) {
    final parts = name.trim().split(RegExp(r'\s+'));
    if (parts.isEmpty || parts.first.isEmpty) return '?';
    if (parts.length == 1) return parts.first.substring(0, 1).toUpperCase();
    return (parts.first.substring(0, 1) + parts.last.substring(0, 1))
        .toUpperCase();
  }
}

// ── Yardımcı widget'lar ───────────────────────────────────────────────────────

class _SectionLabel extends StatelessWidget {
  final String text;
  const _SectionLabel(this.text);

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(18, 20, 18, 7),
    child: Text(
      text,
      style: TextStyle(
        fontSize: 11,
        fontWeight: FontWeight.w700,
        letterSpacing: 1,
        color: context.colors.textTertiary,
      ),
    ),
  );
}

class _MenuCard extends StatelessWidget {
  final List<Widget> children;
  const _MenuCard({required this.children});

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: 16),
    child: AppCard(
      padding: EdgeInsets.zero,
      child: Column(children: children),
    ),
  );
}

class _Divider extends StatelessWidget {
  @override
  Widget build(BuildContext context) =>
      Divider(height: 1, thickness: 1, color: context.colors.cardBorder);
}

class _MenuItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color? color;
  final bool showChevron;
  final VoidCallback onTap;

  const _MenuItem({
    required this.icon,
    required this.label,
    required this.onTap,
    this.color,
    this.showChevron = true,
  });

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final tint = color ?? c.textSecondary;
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Row(
          children: [
            Icon(icon, size: 21, color: tint),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                label,
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  color: color ?? c.textPrimary,
                ),
              ),
            ),
            if (showChevron)
              Icon(
                Icons.chevron_right_rounded,
                size: 19,
                color: c.textTertiary,
              ),
          ],
        ),
      ),
    );
  }
}

class _NotificationsItem extends StatelessWidget {
  const _NotificationsItem();

  /// Tercihi kaydeder; açılınca izni kullanıcının vermesi için cihazın
  /// bildirim ayarları ekranına yönlendirir.
  Future<void> _toggle(bool value) async {
    await NotificationService.setEnabled(value);
    if (value) {
      await AppSettings.openAppSettings(type: AppSettingsType.notification);
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return ValueListenableBuilder<bool>(
      valueListenable: NotificationService.enabled,
      builder: (context, enabled, _) {
        return InkWell(
          onTap: () => _toggle(!enabled),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
            child: Row(
              children: [
                Icon(
                  Icons.notifications_outlined,
                  size: 21,
                  color: c.textSecondary,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    'Bildirimler',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      color: c.textPrimary,
                    ),
                  ),
                ),
                Switch(value: enabled, onChanged: _toggle),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _DarkModeItem extends StatelessWidget {
  const _DarkModeItem();

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return ValueListenableBuilder<ThemeMode>(
      valueListenable: ThemeService.themeMode,
      builder: (context, mode, _) {
        final isDark = mode == ThemeMode.dark;
        return InkWell(
          onTap: () => ThemeService.setDark(!isDark),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
            child: Row(
              children: [
                Icon(
                  Icons.dark_mode_outlined,
                  size: 21,
                  color: c.textSecondary,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    'Koyu Tema',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      color: c.textPrimary,
                    ),
                  ),
                ),
                Switch(value: isDark, onChanged: ThemeService.setDark),
              ],
            ),
          ),
        );
      },
    );
  }
}
