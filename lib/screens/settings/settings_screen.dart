import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:package_info_plus/package_info_plus.dart';

import '../../config/app_colors.dart';
import '../../config/routes.dart';
import '../../providers/client_provider.dart';
import '../../providers/locale_provider.dart';
import '../../providers/session_cleanup_provider.dart';
import '../../services/biometric_service.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final locale = ref.watch(localeProvider);
    final isDark = ref.watch(themeModeProvider);
    final notificationsOn = ref.watch(notificationsEnabledProvider);
    final soundOn = ref.watch(notificationSoundProvider);
    final biometricOn = ref.watch(biometricEnabledProvider);
    final prefsAsync = ref.watch(sharedPreferencesProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(title: const Text('الإعدادات')),
      body: ListView(
        padding: const EdgeInsets.symmetric(vertical: 12),
        children: [
          // ── Profile Header ────────────────────────────
          const _ProfileHeader(),

          // ── Profile Link ──────────────────────────────
          const _SectionHeader(title: 'الحساب'),
          _NavTile(
            icon: Icons.person_outline_rounded,
            title: 'الملف الشخصي',
            subtitle: 'عرض بياناتك الشخصية',
            onTap: () => context.go(AppRoutes.profile),
          ),

          // ── Language ──────────────────────────────────
          const _SectionHeader(title: 'اللغة'),
          prefsAsync.when(
            loading: () => const SizedBox.shrink(),
            error: (_, __) => const SizedBox.shrink(),
            data: (prefs) => Column(
              children: [
                _RadioTile(
                  title: 'العربية',
                  value: 'ar',
                  groupValue: locale,
                  onChanged: (v) =>
                      ref.read(settingsProvider.notifier).setLocale(prefs, v!),
                ),
                _RadioTile(
                  title: 'English',
                  value: 'en',
                  groupValue: locale,
                  onChanged: (v) =>
                      ref.read(settingsProvider.notifier).setLocale(prefs, v!),
                ),
              ],
            ),
          ),

          // ── Appearance ────────────────────────────────
          const _SectionHeader(title: 'المظهر'),
          prefsAsync.when(
            loading: () => const SizedBox.shrink(),
            error: (_, __) => const SizedBox.shrink(),
            data: (prefs) => _SwitchTile(
              icon: Icons.dark_mode_rounded,
              title: 'الوضع الداكن',
              value: isDark,
              onChanged: (v) =>
                  ref.read(settingsProvider.notifier).setThemeMode(prefs, v),
            ),
          ),

          // ── Security ──────────────────────────────────
          const _SectionHeader(title: 'الأمان'),
          FutureBuilder<bool>(
            future: BiometricService.instance.isAvailable(),
            builder: (_, snap) {
              final available = snap.data ?? false;
              return Opacity(
                opacity: available ? 1.0 : 0.55,
                child: _SwitchTile(
                  icon: Icons.fingerprint_rounded,
                  title: 'المصادقة البيومترية',
                  subtitle: available
                      ? 'استخدم بصمة الإصبع أو Face ID للدخول'
                      : 'قريباً — غير مدعوم على هذا الجهاز',
                  value: available ? biometricOn : false,
                  trailing: available
                      ? null
                      : Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 8, vertical: 3),
                          decoration: BoxDecoration(
                            color: Colors.orange.shade700,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: const Text(
                            'قريباً',
                            style: TextStyle(
                                color: Colors.white,
                                fontSize: 11,
                                fontWeight: FontWeight.bold),
                          ),
                        ),
                  onChanged: available
                      ? (v) async {
                          if (v) {
                            final ok =
                                await BiometricService.instance.authenticate();
                            if (!ok) return;
                          }
                          if (context.mounted) {
                            ref
                                .read(settingsProvider.notifier)
                                .setBiometricEnabled(prefsAsync.value!, v);
                          }
                        }
                      : null,
                ),
              );
            },
          ),

          // ── Notifications ─────────────────────────────
          const _SectionHeader(title: 'الإشعارات'),
          prefsAsync.when(
            loading: () => const SizedBox.shrink(),
            error: (_, __) => const SizedBox.shrink(),
            data: (prefs) => Column(
              children: [
                _SwitchTile(
                  icon: Icons.notifications_outlined,
                  title: 'تفعيل الإشعارات',
                  value: notificationsOn,
                  onChanged: (v) => ref
                      .read(settingsProvider.notifier)
                      .setNotificationsEnabled(prefs, v),
                ),
                _SwitchTile(
                  icon: Icons.volume_up_outlined,
                  title: 'صوت الإشعارات',
                  value: soundOn,
                  onChanged: notificationsOn
                      ? (v) => ref
                          .read(settingsProvider.notifier)
                          .setNotificationSound(prefs, v)
                      : null,
                ),
              ],
            ),
          ),

          // ── About ─────────────────────────────────────
          const _SectionHeader(title: 'عن التطبيق'),
          FutureBuilder<PackageInfo>(
            future: PackageInfo.fromPlatform(),
            builder: (_, snap) {
              final version = snap.data?.version ?? '1.0.0';
              final build = snap.data?.buildNumber ?? '1';
              return _InfoTile(
                icon: Icons.info_outline_rounded,
                title: 'الإصدار',
                subtitle: '$version ($build)',
              );
            },
          ),
          const _InfoTile(
            icon: Icons.business_rounded,
            title: 'التطبيق',
            subtitle: 'DEX-Agency — منصة DEX للتسويق الرقمي',
          ),

          const SizedBox(height: 24),

          // ── Sign out ──────────────────────────────────
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: OutlinedButton.icon(
              onPressed: () => _confirmSignOut(context, ref),
              icon: const Icon(Icons.logout_rounded, size: 18),
              label: const Text('تسجيل الخروج'),
              style: OutlinedButton.styleFrom(
                foregroundColor: AppColors.error,
                side: const BorderSide(color: AppColors.error),
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12)),
              ),
            ),
          ),
          const SizedBox(height: 32),
        ],
      ),
    );
  }

  void _confirmSignOut(BuildContext context, WidgetRef ref) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.spaceDeep,
        title: const Text('تسجيل الخروج',
            style: TextStyle(color: AppColors.foreground)),
        content: const Text(
          'هل أنت متأكد من تسجيل الخروج؟',
          style: TextStyle(color: AppColors.foregroundMuted),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('إلغاء',
                style: TextStyle(color: AppColors.mutedForeground)),
          ),
          ElevatedButton(
            onPressed: () async {
              Navigator.pop(ctx);
              await signOutAndClearSession(ref);
              if (context.mounted) {
                context.go(AppRoutes.login);
              }
            },
            style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.error,
                foregroundColor: Colors.white),
            child: const Text('خروج'),
          ),
        ],
      ),
    );
  }
}

class _NavTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String? subtitle;
  final VoidCallback onTap;

  const _NavTile({
    required this.icon,
    required this.title,
    this.subtitle,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.fromLTRB(16, 2, 16, 2),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(
          color: AppColors.card,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: AppColors.border),
        ),
        child: Row(
          children: [
            Icon(icon, size: 18, color: AppColors.mutedForeground),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title,
                      style: const TextStyle(
                          color: AppColors.foreground, fontSize: 14)),
                  if (subtitle != null)
                    Text(subtitle!,
                        style: const TextStyle(
                            color: AppColors.mutedForeground, fontSize: 12)),
                ],
              ),
            ),
            const Icon(Icons.chevron_right_rounded,
                size: 18, color: AppColors.mutedForeground),
          ],
        ),
      ),
    );
  }
}

// ── Helper widgets ────────────────────────────────────────
class _SectionHeader extends StatelessWidget {
  final String title;

  const _SectionHeader({required this.title});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 6),
      child: Text(
        title,
        style: const TextStyle(
          color: AppColors.primary,
          fontSize: 12,
          fontWeight: FontWeight.w700,
          letterSpacing: 0.5,
        ),
      ),
    );
  }
}

class _SwitchTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String? subtitle;
  final bool value;
  final ValueChanged<bool>? onChanged;
  final Widget? trailing;

  const _SwitchTile({
    required this.icon,
    required this.title,
    this.subtitle,
    required this.value,
    required this.onChanged,
    this.trailing,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 2, 16, 2),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: AppColors.border),
      ),
      child: SwitchListTile(
        secondary: Icon(icon, size: 18, color: AppColors.mutedForeground),
        title: trailing != null
            ? Row(children: [
                Text(title,
                    style: const TextStyle(
                        color: AppColors.foreground, fontSize: 14)),
                const SizedBox(width: 8),
                trailing!,
              ])
            : Text(title,
                style:
                    const TextStyle(color: AppColors.foreground, fontSize: 14)),
        subtitle: subtitle != null
            ? Text(
                subtitle!,
                style: const TextStyle(
                  color: AppColors.mutedForeground,
                  fontSize: 12,
                ),
              )
            : null,
        value: value,
        onChanged: onChanged,
        activeThumbColor: AppColors.primary,
        dense: true,
      ),
    );
  }
}

class _RadioTile extends StatelessWidget {
  final String title;
  final String value;
  final String groupValue;
  final ValueChanged<String?> onChanged;

  const _RadioTile({
    required this.title,
    required this.value,
    required this.groupValue,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 2, 16, 2),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(
          color: groupValue == value
              ? AppColors.primary.withValues(alpha: 0.4)
              : AppColors.border,
        ),
      ),
      child: RadioListTile<String>(
        title: Text(title,
            style: const TextStyle(color: AppColors.foreground, fontSize: 14)),
        value: value,
        groupValue: groupValue,
        onChanged: onChanged,
        activeColor: AppColors.primary,
        dense: true,
      ),
    );
  }
}

class _InfoTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;

  const _InfoTile({
    required this.icon,
    required this.title,
    required this.subtitle,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 2, 16, 2),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: [
          Icon(icon, size: 18, color: AppColors.mutedForeground),
          const SizedBox(width: 12),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title,
                  style: const TextStyle(
                      color: AppColors.foreground, fontSize: 14)),
              Text(subtitle,
                  style: const TextStyle(
                      color: AppColors.mutedForeground, fontSize: 12)),
            ],
          ),
        ],
      ),
    );
  }
}

// ── Profile Header ────────────────────────────────────────
class _ProfileHeader extends ConsumerWidget {
  const _ProfileHeader();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profileAsync = ref.watch(clientProfileProvider);

    return GestureDetector(
      onTap: () => context.go(AppRoutes.profile),
      child: Container(
        margin: const EdgeInsets.fromLTRB(16, 8, 16, 8),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        decoration: BoxDecoration(
          color: AppColors.card,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: AppColors.border),
        ),
        child: profileAsync.when(
          loading: () => const _ProfileHeaderSkeleton(),
          error: (_, __) => const _ProfileHeaderFallback(),
          data: (client) {
            if (client == null) return const _ProfileHeaderFallback();
            return Row(
              children: [
                _HeaderAvatar(
                  name: client.name,
                  avatarUrl: client.avatarUrl,
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        client.name,
                        style: const TextStyle(
                          color: AppColors.foreground,
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 2),
                      if (client.email != null && client.email!.isNotEmpty)
                        Text(
                          client.email!,
                          style: const TextStyle(
                            color: AppColors.mutedForeground,
                            fontSize: 12,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                    ],
                  ),
                ),
                const Icon(
                  Icons.chevron_right_rounded,
                  size: 18,
                  color: AppColors.mutedForeground,
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _HeaderAvatar extends StatelessWidget {
  final String name;
  final String? avatarUrl;

  const _HeaderAvatar({required this.name, this.avatarUrl});

  String get _initials {
    final parts = name.trim().split(' ');
    if (parts.length >= 2) return '${parts[0][0]}${parts[1][0]}'.toUpperCase();
    return name.isNotEmpty ? name[0].toUpperCase() : '?';
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 46,
      height: 46,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(color: AppColors.primary, width: 2),
        color: AppColors.spaceDeep,
      ),
      child: avatarUrl != null && avatarUrl!.isNotEmpty
          ? ClipOval(
              child: Image.network(
                avatarUrl!,
                fit: BoxFit.cover,
                errorBuilder: (_, __, ___) => Center(
                  child: Text(_initials,
                      style: const TextStyle(
                          color: AppColors.primary,
                          fontWeight: FontWeight.bold)),
                ),
              ),
            )
          : Center(
              child: Text(_initials,
                  style: const TextStyle(
                      color: AppColors.primary, fontWeight: FontWeight.bold)),
            ),
    );
  }
}

class _ProfileHeaderSkeleton extends StatelessWidget {
  const _ProfileHeaderSkeleton();

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 46,
          height: 46,
          decoration: const BoxDecoration(
            shape: BoxShape.circle,
            color: AppColors.border,
          ),
        ),
        const SizedBox(width: 14),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 120,
                height: 14,
                decoration: BoxDecoration(
                  color: AppColors.border,
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
              const SizedBox(height: 6),
              Container(
                width: 160,
                height: 11,
                decoration: BoxDecoration(
                  color: AppColors.border,
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _ProfileHeaderFallback extends StatelessWidget {
  const _ProfileHeaderFallback();

  @override
  Widget build(BuildContext context) {
    return const Row(
      children: [
        Icon(Icons.person_outline_rounded,
            size: 28, color: AppColors.mutedForeground),
        SizedBox(width: 14),
        Text(
          'الملف الشخصي',
          style: TextStyle(color: AppColors.foregroundMuted, fontSize: 14),
        ),
      ],
    );
  }
}
