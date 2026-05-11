import 'dart:async';
import 'package:flutter/material.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:go_router/go_router.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:timeago/timeago.dart' as timeago;
import '../../core/theme/app_theme.dart';
import '../../core/constants/api.dart';
import '../../data/models/chat.dart';
import '../../data/services/api_client.dart';
import '../../data/services/ws_service.dart';

class ChatListScreen extends StatefulWidget {
  const ChatListScreen({super.key});

  @override
  State<ChatListScreen> createState() => _ChatListScreenState();
}

class _ChatListScreenState extends State<ChatListScreen> {
  List<ChatRoom> _rooms = [];
  bool _loading = true;
  StreamSubscription? _wsSub;

  @override
  void initState() {
    super.initState();
    _loadRooms();
    _listenWs();
  }

  @override
  void dispose() {
    _wsSub?.cancel();
    super.dispose();
  }

  Future<void> _loadRooms() async {
    setState(() => _loading = true);
    try {
      final data = await ApiClient.get(Api.chatRooms);
      final list = (data as List<dynamic>? ?? [])
          .map((e) => ChatRoom.fromJson(e as Map<String, dynamic>))
          .toList();
      setState(() {
        _rooms = list;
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
    _wsSub = WsService.instance.chatStream.listen((msg) {
      final roomId = msg['room_id'] as int?;
      if (roomId == null) return;
      _loadRooms();
    });
  }

  String _formatTime(String? iso) {
    if (iso == null) return '';
    try {
      final dt = DateTime.parse(iso).toLocal();
      return timeago.format(dt, locale: 'th');
    } catch (_) {
      return '';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('nav_chat'.tr())),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _rooms.isEmpty
              ? Center(child: Text('no_data'.tr()))
              : RefreshIndicator(
                  onRefresh: _loadRooms,
                  child: ListView.separated(
                    itemCount: _rooms.length,
                    separatorBuilder: (_, __) => const Divider(height: 1),
                    itemBuilder: (context, index) {
                      final room = _rooms[index];
                      return ListTile(
                        contentPadding: const EdgeInsets.symmetric(
                            horizontal: 16, vertical: 8),
                        leading: CircleAvatar(
                          radius: 26,
                          backgroundColor: AppColors.surfaceVariant,
                          backgroundImage: room.otherAvatar != null
                              ? CachedNetworkImageProvider(room.otherAvatar!)
                              : null,
                          child: room.otherAvatar == null
                              ? Text(
                                  room.otherName.isNotEmpty
                                      ? room.otherName[0]
                                      : '?',
                                  style: const TextStyle(
                                    fontFamily: 'Sarabun',
                                    fontSize: 18,
                                    fontWeight: FontWeight.bold,
                                    color: AppColors.primary,
                                  ),
                                )
                              : null,
                        ),
                        title: Row(
                          children: [
                            Expanded(
                              child: Text(
                                room.otherName,
                                style: Theme.of(context)
                                    .textTheme
                                    .titleSmall
                                    ?.copyWith(fontWeight: FontWeight.w600),
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                            Text(
                              _formatTime(room.lastMessageAt),
                              style: Theme.of(context)
                                  .textTheme
                                  .bodySmall
                                  ?.copyWith(fontSize: 11),
                            ),
                          ],
                        ),
                        subtitle: room.lastMessage != null
                            ? Text(
                                room.lastMessage!,
                                style: Theme.of(context)
                                    .textTheme
                                    .bodySmall
                                    ?.copyWith(
                                      color: room.unreadCount > 0
                                          ? AppColors.textPrimary
                                          : AppColors.textSecondary,
                                      fontWeight: room.unreadCount > 0
                                          ? FontWeight.w600
                                          : FontWeight.w400,
                                    ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              )
                            : null,
                        trailing: room.unreadCount > 0
                            ? Container(
                                width: 22,
                                height: 22,
                                decoration: const BoxDecoration(
                                  color: AppColors.primary,
                                  shape: BoxShape.circle,
                                ),
                                child: Center(
                                  child: Text(
                                    room.unreadCount > 99
                                        ? '99+'
                                        : '${room.unreadCount}',
                                    style: const TextStyle(
                                      fontFamily: 'Sarabun',
                                      fontSize: 10,
                                      fontWeight: FontWeight.bold,
                                      color: Colors.white,
                                    ),
                                  ),
                                ),
                              )
                            : null,
                        onTap: () => context.push(
                          '/chat/${room.id}',
                          extra: {'otherName': room.otherName},
                        ),
                      );
                    },
                  ),
                ),
    );
  }
}
