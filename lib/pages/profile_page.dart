import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../services/auth_service.dart';
import '../services/theme_service.dart';
import '../theme/app_colors.dart';
import '../models/user_model.dart';
import 'auth/login_page.dart';
import 'cards_page.dart';
import 'recurring_payments_page.dart';

class ProfilePage extends StatelessWidget {
  const ProfilePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 20),

              // Profil başlık — ad soyad Firestore'dan
              FutureBuilder<UserModel?>(
                future: AuthService().getCurrentUserModel(),
                builder: (context, snapshot) {
                  final name =
                      snapshot.data?.fullName ??
                      FirebaseAuth.instance.currentUser?.displayName ??
                      'Kullanıcı';
                  final email =
                      snapshot.data?.email ??
                      FirebaseAuth.instance.currentUser?.email ??
                      '';

                  return Row(
                    children: [
                      Container(
                        width: 56,
                        height: 56,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: AppColors.accent,
                            width: 2,
                          ),
                          color: context.colors.surface,
                        ),
                        child: const Icon(
                          Icons.person_outline_rounded,
                          size: 28,
                          color: AppColors.accent,
                        ),
                      ),
                      const SizedBox(width: 14),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            name,
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w600,
                              color: context.colors.textPrimary,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            email,
                            style: TextStyle(
                              fontSize: 13,
                              color: context.colors.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ],
                  );
                },
              ),
              const SizedBox(height: 28),

              // Ödeme araçları
              _SectionLabel('Ödeme Araçları'),
              const SizedBox(height: 8),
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
                ],
              ),
              const SizedBox(height: 24),

              // Görünüm
              _SectionLabel('Görünüm'),
              const SizedBox(height: 8),
              _MenuCard(
                children: const [
                  _MenuSwitchItem(
                    icon: Icons.dark_mode_outlined,
                    label: 'Karanlık Mod',
                  ),
                ],
              ),
              const SizedBox(height: 24),

              // Hesap
              _SectionLabel('Hesap'),
              const SizedBox(height: 8),
              _MenuCard(
                children: [
                  _MenuItem(
                    icon: Icons.logout_rounded,
                    label: 'Çıkış Yap',
                    labelColor: AppColors.danger,
                    iconColor: AppColors.danger,
                    iconBg: AppColors.danger.withOpacity(0.1),
                    onTap: () => _confirmSignOut(context),
                  ),
                ],
              ),
              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }

  void _confirmSignOut(BuildContext context) {
    showDialog(
      context: context,
      barrierColor: Colors.black.withOpacity(0.4),
      builder: (dialogContext) => Dialog(
        backgroundColor: Colors.transparent,
        elevation: 0,
        child: Container(
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: dialogContext.colors.surface,
            borderRadius: BorderRadius.circular(24),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // İkon
              Container(
                width: 56,
                height: 56,
                decoration: BoxDecoration(
                  color: AppColors.danger.withOpacity(0.1),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.logout_rounded,
                  size: 26,
                  color: AppColors.danger,
                ),
              ),
              const SizedBox(height: 16),

              // Başlık
              Text(
                'Çıkış Yap',
                style: TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.w700,
                  color: dialogContext.colors.textPrimary,
                ),
              ),
              const SizedBox(height: 8),

              // Açıklama
              Text(
                'Hesabından çıkmak istediğine\nemin misin?',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 14,
                  height: 1.5,
                  color: dialogContext.colors.textSecondary,
                ),
              ),
              const SizedBox(height: 24),

              // Butonlar
              Row(
                children: [
                  Expanded(
                    child: GestureDetector(
                      onTap: () => Navigator.pop(dialogContext),
                      child: Container(
                        padding: const EdgeInsets.symmetric(vertical: 13),
                        decoration: BoxDecoration(
                          color: dialogContext.colors.surfaceVariant,
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(
                            color: dialogContext.colors.cardBorder,
                            width: 0.5,
                          ),
                        ),
                        child: Center(
                          child: Text(
                            'İptal',
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w500,
                              color: dialogContext.colors.textPrimary,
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
                          color: AppColors.danger,
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: const Center(
                          child: Text(
                            'Çıkış Yap',
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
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
}

// ── Yardımcı widget'lar ───────────────────────────────────────────────────────

class _SectionLabel extends StatelessWidget {
  final String text;
  const _SectionLabel(this.text);

  @override
  Widget build(BuildContext context) => Text(
    text,
    style: TextStyle(
      fontSize: 13,
      fontWeight: FontWeight.w600,
      color: context.colors.textPrimary,
    ),
  );
}

class _MenuCard extends StatelessWidget {
  final List<Widget> children;
  const _MenuCard({required this.children});

  @override
  Widget build(BuildContext context) => Container(
    decoration: BoxDecoration(
      color: context.colors.surface,
      borderRadius: BorderRadius.circular(16),
      border: Border.all(color: context.colors.cardBorder, width: 0.5),
    ),
    child: Column(children: children),
  );
}

class _MenuItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color? labelColor;
  final Color? iconColor;
  final Color? iconBg;
  final VoidCallback onTap;

  const _MenuItem({
    required this.icon,
    required this.label,
    required this.onTap,
    this.labelColor,
    this.iconColor,
    this.iconBg,
  });

  @override
  Widget build(BuildContext context) => InkWell(
    onTap: onTap,
    borderRadius: BorderRadius.circular(16),
    child: Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      child: Row(
        children: [
          Container(
            width: 34,
            height: 34,
            decoration: BoxDecoration(
              color: iconBg ?? AppColors.accent.withOpacity(0.15),
              shape: BoxShape.circle,
            ),
            child: Icon(
              icon,
              size: 18,
              color: iconColor ?? AppColors.accent,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              label,
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w500,
                color: labelColor ?? context.colors.textPrimary,
              ),
            ),
          ),
          Icon(
            Icons.chevron_right_rounded,
            size: 18,
            color: (iconColor ?? context.colors.textTertiary).withOpacity(0.4),
          ),
        ],
      ),
    ),
  );
}

class _MenuSwitchItem extends StatelessWidget {
  final IconData icon;
  final String label;

  const _MenuSwitchItem({required this.icon, required this.label});

  @override
  Widget build(BuildContext context) => ValueListenableBuilder<ThemeMode>(
    valueListenable: ThemeService.themeMode,
    builder: (context, mode, _) {
      final isDark = mode == ThemeMode.dark;
      return InkWell(
        onTap: () => ThemeService.setDark(!isDark),
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          child: Row(
            children: [
              Container(
                width: 34,
                height: 34,
                decoration: BoxDecoration(
                  color: AppColors.accent.withOpacity(0.15),
                  shape: BoxShape.circle,
                ),
                child: Icon(icon, size: 18, color: AppColors.accent),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  label,
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                    color: context.colors.textPrimary,
                  ),
                ),
              ),
              Switch(
                value: isDark,
                onChanged: ThemeService.setDark,
              ),
            ],
          ),
        ),
      );
    },
  );
}
