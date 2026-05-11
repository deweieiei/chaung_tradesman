import 'dart:async';
import 'package:flutter/material.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:go_router/go_router.dart';
import 'package:timeago/timeago.dart' as timeago;
import '../../core/theme/app_theme.dart';
import '../../core/constants/api.dart';
import '../../data/models/notification.dart';
import '../../data/services/api_client.dart';
import '../../data/services/ws_service.dart';

class NotificationsScreen extends StatefulWidget {
  const NotificationsScreen({super.key});

  @override
  State<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen> {
  List<AppNotification> _notifications = [];
  bool _loading = true;
  bool _markingAll = false;
  StreamSubscription? _wsSub;

  @override
  void initState() {
    super.initState();
    _loadNotifications();
    _listenWs();
  }

  @override
  void dispose() {
    _wsSub?.cancel();
    super.dispose();
  }

  Future<void> _loadNotifications() async {
    setState(() => _loading = true);
    try {
      final data = await ApiClient.get(Api.notifications);
      final list = (data as List<dynamic>? ?? [])
          .map((e) =>
              AppNotification.fromJson(e as Map<String, dynamic>))
          .toList();
      setState(() {
        _notifications = list;
        _loading = false;
      });
    } on ApiException catch (e) {
      setState(() => _loading = false);
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(e.message)));
      }
    }
  }

  void _listenWs() {
    _wsSub = WsService.instance.notifStream.listen((msg) {
      final data = msg['notification'] as Map<String, dynamic>?;
      if (data != null) {
        final newNotif = AppNotification.fromJson(data);
        setState(() => _notifications.insert(0, newNotif));
      }
    });
  }

  Future<void> _markRead(AppNotification notif) async {
    if (notif.isRead) {
      _navigate(notif);
      return;
    }
    try {
      await ApiClient.patch(Api.notifRead(notif.id));
      final idx = _notifications.indexWhere((n) => n.id == notif.id);
      if (idx != -1) {
        final updated = AppNotification(
          id: notif.id,
          type: notif.type,
          title: notif.title,
          body: notif.body,
          meta: notif.meta,
          isRead: true,
          createdAt: notif.createdAt,
        );
        setState(() => _notifications[idx] = updated);
      }
    } catch (_) {}
    _navigate(notif);
  }

  void _navigate(AppNotification notif) {
    final data = notif.meta;
    if (data == null) return;
    final jobId = data['job_id'];
    final matchId = data['match_id'];
    if (matchId != null) {
      context.push('/matches/$matchId');
    } else if (jobId != null) {
      context.push('/jobs/$jobId');
    }
  }

  Future<void> _markAllRead() async {
    setState(() => _markingAll = true);
    try {
      await ApiClient.patch(Api.notifReadAll);
      setState(() {
        _notifications = _notifications.map<AppNotification>((n) => AppNotification(
              id: n.id,
              type: n.type,
              title: n.title,
              body: n.body,
              meta: n.meta,
              isRead: true,
              createdAt: n.createdAt,
            )).toList();
      });
    } on ApiException catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(e.message)));
      }
    } finally {
      if (mounted) setState(() => _markingAll = false);
    }
  }

  String _formatTime(String iso) {
    try {
      final dt = DateTime.parse(iso).toLocal();
      return timeago.format(dt, locale: 'th');
    } catch (_) {
      return '';
    }
  }

  IconData _notifIcon(String type) {
    switch (type) {
      case 'new_application':  return Icons.people_outline;
      case 'job_started':      return Icons.build_outlined;
      case 'job_completed':    return Icons.check_circle_outline;
      case 'job_cancelled':    return Icons.cancel_outlined;
      case 'new_message':      return Icons.chat_bubble_outline;
      case 'match_accepted':   return Icons.celebration_outlined;
      case 'rating_received':  return Icons.star_outline;
      case 'verify_approved':  return Icons.verified_outlined;
      case 'verify_rejected':  return Icons.gpp_bad_outlined;
      default:                 return Icons.notifications_outlined;
    }
  }

  Color _notifColor(String type) {
    switch (type) {
      case 'new_application': return AppColors.info;
      case 'job_started':     return AppColors.warning;
      case 'job_completed':
      case 'match_accepted':
      case 'verify_approved': return AppColors.success;
      case 'job_cancelled':
      case 'verify_rejected': return AppColors.error;
      case 'new_message':     return AppColors.primary;
      default:                return AppColors.textSecondary;
    }
  }

  @override
  Widget build(BuildContext context) {
    final unreadCount = _notifications.where((n) => !n.isRead).length;

    return Scaffold(
      appBar: AppBar(
        title: Text('nav_notifications'.tr()),
        actions: [
          if (unreadCount > 0)
            _markingAll
                ? const Padding(
                    padding: EdgeInsets.all(14),
                    child: SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(strokeWidth: 2)),
                  )
                : TextButton(
                    onPressed: _markAllRead,
                    child: Text(
                      'อ่านทั้งหมด',
                      style: const TextStyle(
                          fontFamily: 'Sarabun',
                          color: AppColors.primary,
                          fontWeight: FontWeight.w600),
                    ),
                  ),
        ],
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _notifications.isEmpty
              ? Center(child: Text('no_data'.tr()))
              : RefreshIndicator(
                  onRefresh: _loadNotifications,
                  child: ListView.separated(
                    itemCount: _notifications.length,
                    separatorBuilder: (_, __) =>
                        const Divider(height: 1),
                    itemBuilder: (context, index) {
                      final notif = _notifications[index];
                      final color = _notifColor(notif.type);
                      return ListTile(
                        contentPadding: const EdgeInsets.symmetric(
                            horizontal: 16, vertical: 10),
                        tileColor: notif.isRead
                            ? null
                            : AppColors.primary.withOpacity(0.04),
                        leading: Container(
                          width: 44,
                          height: 44,
                          decoration: BoxDecoration(
                            color: color.withOpacity(0.12),
                            shape: BoxShape.circle,
                          ),
                          child: Icon(_notifIcon(notif.type),
                              size: 22, color: color),
                        ),
                        title: Row(
                          children: [
                            Expanded(
                              child: Text(
                                notif.title,
                                style: Theme.of(context)
                                    .textTheme
                                    .titleSmall
                                    ?.copyWith(
                                      fontWeight: notif.isRead
                                          ? FontWeight.w500
                                          : FontWeight.w700,
                                    ),
                              ),
                            ),
                            if (!notif.isRead)
                              Container(
                                width: 8,
                                height: 8,
                                decoration: const BoxDecoration(
                                  color: AppColors.primary,
                                  shape: BoxShape.circle,
                                ),
                              ),
                          ],
                        ),
                        subtitle: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            if (notif.body != null) ...[
                              const SizedBox(height: 3),
                              Text(
                                notif.body!,
                                style: Theme.of(context)
                                    .textTheme
                                    .bodySmall
                                    ?.copyWith(
                                        color: AppColors.textSecondary),
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ],
                            const SizedBox(height: 4),
                            Text(
                              _formatTime(notif.createdAt),
                              style: Theme.of(context)
                                  .textTheme
                                  .bodySmall
                                  ?.copyWith(
                                      fontSize: 11,
                                      color: AppColors.textHint),
                            ),
                          ],
                        ),
                        onTap: () => _markRead(notif),
                      );
                    },
                  ),
                ),
    );
  }
}
