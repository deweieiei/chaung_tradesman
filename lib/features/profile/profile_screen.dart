import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:cached_network_image/cached_network_image.dart';

import '../../core/theme/app_theme.dart';
import '../../core/constants/api.dart';
import '../../data/services/api_client.dart';
import '../../providers/auth_provider.dart';
import '../../widgets/common/app_button.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});
  @override State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  Map<String, dynamic>? _stats;
  bool _loadingStats = false;

  @override
  void initState() { super.initState(); _loadStats(); }

  Future<void> _loadStats() async {
    setState(() => _loadingStats = true);
    try {
      final data = await ApiClient.get(Api.workerStats);
      setState(() => _stats = data);
    } catch (_) {} finally { setState(() => _loadingStats = false); }
  }

  Future<void> _logout() async {
    final ok = await showDialog<bool>(context: context,
      builder: (_) => AlertDialog(
        title: Text('logout_confirm_title'.tr()),
        content: Text('logout_confirm_body'.tr()),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false),
              child: Text('btn_cancel'.tr())),
          TextButton(onPressed: () => Navigator.pop(context, true),
              child: Text('btn_logout'.tr(),
                  style: const TextStyle(color: AppColors.error))),
        ],
      ),
    );
    if (ok == true && mounted) context.read<AuthProvider>().logout();
  }

  @override
  Widget build(BuildContext context) {
    final user = context.watch<AuthProvider>().user;
    final wp   = user?.workerProfile;

    return Scaffold(
      appBar: AppBar(title: Text('profile_title'.tr())),
      body: RefreshIndicator(
        onRefresh: () async { _loadStats(); context.read<AuthProvider>().refreshUser(); },
        child: ListView(padding: const EdgeInsets.all(16), children: [
          // Avatar + Name
          Center(child: Column(children: [
            GestureDetector(
              onTap: () => context.push('/profile/edit'),
              child: CircleAvatar(
                radius: 48,
                backgroundColor: AppColors.primaryLight,
                backgroundImage: wp?.avatarUrl != null
                    ? CachedNetworkImageProvider(wp!.avatarUrl!)
                    : null,
                child: wp?.avatarUrl == null
                    ? Text(user?.firstName.substring(0, 1).toUpperCase() ?? '?',
                        style: const TextStyle(fontFamily: 'Sarabun', fontSize: 28,
                            fontWeight: FontWeight.w700, color: AppColors.primary))
                    : null,
              ),
            ),
            const SizedBox(height: 12),
            Text(user?.fullName ?? '',
                style: const TextStyle(fontFamily: 'Sarabun', fontSize: 20,
                    fontWeight: FontWeight.w700)),
            const SizedBox(height: 4),
            if (wp?.isVerified == true)
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                decoration: BoxDecoration(color: AppColors.successLight,
                    borderRadius: BorderRadius.circular(20)),
                child: Text('✓ ${'verified_badge'.tr()}',
                    style: const TextStyle(fontFamily: 'Sarabun', fontSize: 13,
                        color: AppColors.success)),
              )
            else
              TextButton.icon(
                onPressed: () => context.push('/verify'),
                icon: const Icon(Icons.verified_user_outlined, size: 16),
                label: Text('btn_verify_now'.tr(),
                    style: const TextStyle(fontFamily: 'Sarabun', fontSize: 13)),
              ),
          ])),
          const SizedBox(height: 20),

          // Stats cards
          if (_stats != null)
            Row(children: [
              _StatCard('completed_jobs'.tr(), '${_stats!['completedJobs'] ?? 0}',
                  Icons.check_circle_outline, AppColors.success),
              const SizedBox(width: 8),
              _StatCard('active_jobs'.tr(), '${_stats!['activeJobs'] ?? 0}',
                  Icons.work_outline, AppColors.primary),
              const SizedBox(width: 8),
              _StatCard('rating_avg'.tr(),
                  '${((_stats!['ratingAvg'] ?? 0.0) as num).toStringAsFixed(1)}',
                  Icons.star_outline, AppColors.warning),
              const SizedBox(width: 8),
              _StatCard('nav_tickets'.tr(), '${_stats!['ticketsBalance'] ?? 0}',
                  Icons.confirmation_number_outlined, AppColors.info),
            ]),
          const SizedBox(height: 20),

          // Bio
          if (wp?.bio != null && wp!.bio!.isNotEmpty) ...[
            Text('bio_label'.tr(),
                style: const TextStyle(fontFamily: 'Sarabun', fontSize: 13,
                    color: AppColors.textSecondary, fontWeight: FontWeight.w600)),
            const SizedBox(height: 4),
            Text(wp.bio!, style: const TextStyle(fontFamily: 'Sarabun',
                fontSize: 14, height: 1.5)),
            const SizedBox(height: 16),
          ],

          // Menu items
          _MenuItem(Icons.edit_outlined, 'btn_edit_profile'.tr(),
              () => context.push('/profile/edit')),
          _MenuItem(Icons.build_outlined, 'btn_manage_skills'.tr(),
              () => context.push('/profile/skills')),
          _MenuItem(Icons.location_on_outlined, 'btn_manage_areas'.tr(),
              () => context.push('/profile/areas')),
          _MenuItem(Icons.verified_user_outlined, 'verify_title'.tr(),
              () => context.push('/verify')),
          _MenuItem(Icons.confirmation_number_outlined, 'nav_tickets'.tr(),
              () => context.go('/tickets')),

          const Divider(height: 32),

          // Language
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 4),
            child: Row(children: [
              const Icon(Icons.language, size: 22, color: AppColors.textSecondary),
              const SizedBox(width: 16),
              Text('settings_language'.tr(),
                  style: const TextStyle(fontFamily: 'Sarabun', fontSize: 15)),
              const Spacer(),
              ChoiceChip(label: Text('lang_th'.tr()), selected: context.locale.languageCode == 'th',
                  onSelected: (_) => context.setLocale(const Locale('th'))),
              const SizedBox(width: 8),
              ChoiceChip(label: Text('lang_en'.tr()), selected: context.locale.languageCode == 'en',
                  onSelected: (_) => context.setLocale(const Locale('en'))),
            ]),
          ),
          const Divider(height: 32),

          AppButton(label: 'btn_logout'.tr(), outlined: true,
              onPressed: _logout),
          const SizedBox(height: 16),
        ]),
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  final String label, value;
  final IconData icon;
  final Color color;
  const _StatCard(this.label, this.value, this.icon, this.color);

  @override
  Widget build(BuildContext context) => Expanded(
    child: Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: color.withAlpha(25),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(children: [
        Icon(icon, color: color, size: 22),
        const SizedBox(height: 4),
        Text(value, style: TextStyle(fontFamily: 'Sarabun', fontSize: 18,
            fontWeight: FontWeight.w700, color: color)),
        Text(label, style: const TextStyle(fontFamily: 'Sarabun', fontSize: 10,
            color: AppColors.textSecondary),
            textAlign: TextAlign.center, maxLines: 1,
            overflow: TextOverflow.ellipsis),
      ]),
    ),
  );
}

class _MenuItem extends StatelessWidget {
  final IconData icon;
  final String   label;
  final VoidCallback onTap;
  const _MenuItem(this.icon, this.label, this.onTap);

  @override
  Widget build(BuildContext context) => ListTile(
    leading: Icon(icon, color: AppColors.textSecondary),
    title:   Text(label, style: const TextStyle(fontFamily: 'Sarabun', fontSize: 15)),
    trailing: const Icon(Icons.chevron_right, color: AppColors.textSecondary),
    contentPadding: EdgeInsets.zero,
    onTap: onTap,
  );
}
