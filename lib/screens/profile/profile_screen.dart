import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../config/app_colors.dart';
import '../../config/routes.dart';
import '../../models/client_model.dart';
import '../../providers/client_provider.dart';
import '../../utils/app_date_formatter.dart';
import '../../widgets/common/error_widget.dart';
import '../../widgets/common/shimmer_loading.dart';

class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profileAsync = ref.watch(clientProfileProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('الملف الشخصي'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh_rounded),
            onPressed: () => ref.invalidate(clientProfileProvider),
          ),
        ],
      ),
      body: profileAsync.when(
        loading: () => const Padding(
          padding: EdgeInsets.all(16),
          child: StatsRowShimmer(count: 3),
        ),
        error: (e, _) => AppErrorWidget(
          message: 'تعذر تحميل الملف الشخصي',
          onRetry: () => ref.invalidate(clientProfileProvider),
        ),
        data: (client) {
          if (client == null) {
            return const Center(
              child: Text(
                'لا توجد بيانات للملف الشخصي',
                style: TextStyle(color: AppColors.foregroundMuted),
              ),
            );
          }
          return _ProfileBody(client: client);
        },
      ),
    );
  }
}

// ── Body ──────────────────────────────────────────────────
class _ProfileBody extends StatelessWidget {
  final ClientModel client;

  const _ProfileBody({required this.client});

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
      children: [
        // ── Avatar + Name ─────────────────────────────
        Center(
          child: Column(
            children: [
              _Avatar(name: client.name, avatarUrl: client.avatarUrl),
              const SizedBox(height: 16),
              Text(
                client.name,
                style: const TextStyle(
                  color: AppColors.foreground,
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 4),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                decoration: BoxDecoration(
                  color: AppColors.primary.withOpacity(0.12),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                      color: AppColors.primary.withOpacity(0.4), width: 1),
                ),
                child: const Text(
                  'عميل',
                  style: TextStyle(
                    color: AppColors.primary,
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
        ),

        const SizedBox(height: 32),

        // ── Info Tiles ────────────────────────────────
        _SectionHeader(title: 'معلومات الحساب'),

        if (client.email != null && client.email!.isNotEmpty)
          _InfoTile(
            icon: Icons.email_outlined,
            label: 'البريد الإلكتروني',
            value: client.email!,
          ),

        if (client.phone != null && client.phone!.isNotEmpty)
          _InfoTile(
            icon: Icons.phone_outlined,
            label: 'رقم الهاتف',
            value: client.phone!,
          ),

        _InfoTile(
          icon: Icons.calendar_today_outlined,
          label: 'تاريخ التسجيل',
          value: AppDateFormatter.formatDate(client.createdAt),
        ),

        if (client.notes != null && client.notes!.isNotEmpty) ...[
          const SizedBox(height: 8),
          _SectionHeader(title: 'ملاحظات'),
          _NotesTile(notes: client.notes!),
        ],

        const SizedBox(height: 24),

        // ── Settings Link ─────────────────────────────
        _ActionTile(
          icon: Icons.settings_outlined,
          label: 'الإعدادات',
          onTap: () => context.go(AppRoutes.settings),
        ),
      ],
    );
  }
}

// ── Avatar ────────────────────────────────────────────────
class _Avatar extends StatelessWidget {
  final String name;
  final String? avatarUrl;

  const _Avatar({required this.name, this.avatarUrl});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 100,
      height: 100,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(color: AppColors.primary, width: 2.5),
        color: AppColors.spaceDeep,
      ),
      child: avatarUrl != null && avatarUrl!.isNotEmpty
          ? ClipOval(
              child: Image.network(
                avatarUrl!,
                fit: BoxFit.cover,
                errorBuilder: (_, __, ___) => _Initials(name: name),
              ),
            )
          : _Initials(name: name),
    );
  }
}

class _Initials extends StatelessWidget {
  final String name;

  const _Initials({required this.name});

  String get _initials {
    final parts = name.trim().split(' ');
    if (parts.length >= 2) {
      return '${parts[0][0]}${parts[1][0]}'.toUpperCase();
    }
    return name.isNotEmpty ? name[0].toUpperCase() : '?';
  }

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Text(
        _initials,
        style: const TextStyle(
          color: AppColors.primary,
          fontSize: 32,
          fontWeight: FontWeight.bold,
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
      padding: const EdgeInsets.fromLTRB(4, 0, 4, 8),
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

class _InfoTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;

  const _InfoTile({
    required this.icon,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(12),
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
                Text(
                  label,
                  style: const TextStyle(
                    color: AppColors.mutedForeground,
                    fontSize: 11,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  value,
                  style: const TextStyle(
                    color: AppColors.foreground,
                    fontSize: 14,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _NotesTile extends StatelessWidget {
  final String notes;

  const _NotesTile({required this.notes});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.border),
      ),
      child: Text(
        notes,
        style: const TextStyle(
          color: AppColors.foregroundMuted,
          fontSize: 14,
          height: 1.5,
        ),
      ),
    );
  }
}

class _ActionTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  const _ActionTile({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        decoration: BoxDecoration(
          color: AppColors.card,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: AppColors.border),
        ),
        child: Row(
          children: [
            Icon(icon, size: 18, color: AppColors.mutedForeground),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                label,
                style: const TextStyle(
                  color: AppColors.foreground,
                  fontSize: 14,
                ),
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
