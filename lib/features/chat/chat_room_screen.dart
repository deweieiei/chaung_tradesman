import 'dart:async';
import 'package:flutter/material.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:image_picker/image_picker.dart';
import 'package:dio/dio.dart';
import 'package:provider/provider.dart';
import '../../core/theme/app_theme.dart';
import '../../core/constants/api.dart';
import '../../data/models/chat.dart';
import '../../data/services/api_client.dart';
import '../../data/services/ws_service.dart';
import '../../providers/auth_provider.dart';

class ChatRoomScreen extends StatefulWidget {
  final int roomId;
  final String otherName;

  const ChatRoomScreen({
    super.key,
    required this.roomId,
    required this.otherName,
  });

  @override
  State<ChatRoomScreen> createState() => _ChatRoomScreenState();
}

class _ChatRoomScreenState extends State<ChatRoomScreen> {
  final List<ChatMessage> _messages = [];
  final _msgCtrl = TextEditingController();
  final _scrollCtrl = ScrollController();
  bool _loading = true;
  bool _sending = false;
  bool _uploading = false;
  StreamSubscription? _wsSub;
  int? _myUserId;

  @override
  void initState() {
    super.initState();
    _myUserId = context.read<AuthProvider>().user?.id;
    _loadMessages();
    _markRead();
    _listenWs();
  }

  @override
  void dispose() {
    _msgCtrl.dispose();
    _scrollCtrl.dispose();
    _wsSub?.cancel();
    super.dispose();
  }

  Future<void> _loadMessages() async {
    setState(() => _loading = true);
    try {
      final data = await ApiClient.get(
        Api.chatMessages(widget.roomId),
        params: {'limit': 50},
      );
      final list = (data as List<dynamic>? ?? [])
          .map((e) => ChatMessage.fromJson(e as Map<String, dynamic>))
          .toList();
      setState(() {
        _messages.clear();
        _messages.addAll(list.reversed.toList());
        _loading = false;
      });
      _scrollToBottom();
    } on ApiException catch (e) {
      setState(() => _loading = false);
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(e.message)));
      }
    }
  }

  Future<void> _markRead() async {
    try {
      await ApiClient.patch(Api.chatRoomRead(widget.roomId));
    } catch (_) {}
  }

  void _listenWs() {
    _wsSub = WsService.instance.chatStream.listen((msg) {
      final roomId = msg['room_id'] as int?;
      if (roomId != widget.roomId) return;

      final msgData = msg['message'] as Map<String, dynamic>?;
      if (msgData != null) {
        final newMsg = ChatMessage.fromJson(msgData);
        setState(() => _messages.add(newMsg));
        _scrollToBottom();
        _markRead();
      }
    });
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollCtrl.hasClients) {
        _scrollCtrl.animateTo(
          _scrollCtrl.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }

  Future<void> _sendText() async {
    final text = _msgCtrl.text.trim();
    if (text.isEmpty) return;
    _msgCtrl.clear();

    setState(() => _sending = true);
    try {
      final result = await ApiClient.post(
        Api.chatMessages(widget.roomId),
        data: {'content': text, 'message_type': 'text'},
      );
      final newMsg = ChatMessage.fromJson(result as Map<String, dynamic>);
      setState(() => _messages.add(newMsg));
      _scrollToBottom();
    } on ApiException catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(e.message)));
      }
    } finally {
      if (mounted) setState(() => _sending = false);
    }
  }

  Future<void> _pickAndSendImage() async {
    final picker = ImagePicker();
    final file = await picker.pickImage(
      source: ImageSource.gallery,
      maxWidth: 1200,
      imageQuality: 80,
    );
    if (file == null) return;

    setState(() => _uploading = true);
    try {
      final formData = FormData.fromMap({
        'image': await MultipartFile.fromFile(file.path,
            filename: file.name),
      });
      final uploadResult = await ApiClient.upload(
        '${Api.uploadImage}?purpose=chat',
        formData,
      );
      final imageUrl = uploadResult['url'] ?? uploadResult['image_url'] ?? '';

      final result = await ApiClient.post(
        Api.chatMessages(widget.roomId),
        data: {'message_type': 'image', 'image_url': imageUrl},
      );
      final newMsg = ChatMessage.fromJson(result as Map<String, dynamic>);
      setState(() => _messages.add(newMsg));
      _scrollToBottom();
    } on ApiException catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(e.message)));
      }
    } finally {
      if (mounted) setState(() => _uploading = false);
    }
  }

  bool _isMyMessage(ChatMessage msg) => msg.senderId == _myUserId;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.otherName),
      ),
      body: Column(
        children: [
          // Messages
          Expanded(
            child: _loading
                ? const Center(child: CircularProgressIndicator())
                : _messages.isEmpty
                    ? Center(child: Text('no_data'.tr()))
                    : ListView.builder(
                        controller: _scrollCtrl,
                        padding: const EdgeInsets.symmetric(
                            vertical: 10, horizontal: 12),
                        itemCount: _messages.length,
                        itemBuilder: (context, index) {
                          final msg = _messages[index];
                          final isMe = _isMyMessage(msg);
                          return _MessageBubble(
                              message: msg, isMe: isMe);
                        },
                      ),
          ),

          // Input bar
          Container(
            decoration: BoxDecoration(
              color: AppColors.surface,
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.05),
                  blurRadius: 8,
                  offset: const Offset(0, -2),
                ),
              ],
            ),
            padding: EdgeInsets.only(
              left: 12,
              right: 12,
              top: 8,
              bottom: MediaQuery.of(context).viewInsets.bottom + 8,
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                // Image picker
                IconButton(
                  onPressed: _uploading ? null : _pickAndSendImage,
                  icon: _uploading
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child:
                              CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Icon(Icons.image_outlined,
                          color: AppColors.textSecondary),
                ),

                // Text input
                Expanded(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxHeight: 120),
                    child: TextField(
                      controller: _msgCtrl,
                      maxLines: null,
                      textInputAction: TextInputAction.newline,
                      decoration: InputDecoration(
                        hintText: 'chat_hint'.tr(),
                        contentPadding: const EdgeInsets.symmetric(
                            horizontal: 14, vertical: 10),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(24),
                          borderSide:
                              const BorderSide(color: AppColors.border),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(24),
                          borderSide:
                              const BorderSide(color: AppColors.border),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(24),
                          borderSide: const BorderSide(
                              color: AppColors.primary, width: 1.5),
                        ),
                        filled: true,
                        fillColor: AppColors.surfaceVariant,
                      ),
                      style: const TextStyle(
                          fontFamily: 'Sarabun', fontSize: 14),
                    ),
                  ),
                ),

                const SizedBox(width: 8),

                // Send button
                AnimatedContainer(
                  duration: const Duration(milliseconds: 150),
                  child: IconButton(
                    onPressed: _sending ? null : _sendText,
                    style: IconButton.styleFrom(
                      backgroundColor: AppColors.primary,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.all(10),
                    ),
                    icon: _sending
                        ? const SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(
                                strokeWidth: 2, color: Colors.white),
                          )
                        : const Icon(Icons.send_rounded, size: 20),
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

class _MessageBubble extends StatelessWidget {
  final ChatMessage message;
  final bool isMe;

  const _MessageBubble({required this.message, required this.isMe});

  bool get _isImage => message.imageUrl != null;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Row(
        mainAxisAlignment:
            isMe ? MainAxisAlignment.end : MainAxisAlignment.start,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          if (!isMe)
            const CircleAvatar(
              radius: 14,
              backgroundColor: AppColors.surfaceVariant,
              child: Icon(Icons.person, size: 16, color: AppColors.textHint),
            ),
          if (!isMe) const SizedBox(width: 8),
          Flexible(
            child: Container(
              constraints: BoxConstraints(
                maxWidth: MediaQuery.of(context).size.width * 0.72,
              ),
              padding: _isImage
                  ? EdgeInsets.zero
                  : const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              decoration: BoxDecoration(
                color: isMe ? AppColors.primary : AppColors.surfaceVariant,
                borderRadius: BorderRadius.only(
                  topLeft: const Radius.circular(18),
                  topRight: const Radius.circular(18),
                  bottomLeft: Radius.circular(isMe ? 18 : 4),
                  bottomRight: Radius.circular(isMe ? 4 : 18),
                ),
              ),
              child: _isImage
                  ? ClipRRect(
                      borderRadius: BorderRadius.circular(14),
                      child: CachedNetworkImage(
                        imageUrl: message.imageUrl!,
                        width: 220,
                        fit: BoxFit.cover,
                        placeholder: (_, __) => Container(
                          width: 220,
                          height: 150,
                          color: AppColors.surfaceVariant,
                          child: const Center(
                              child: CircularProgressIndicator()),
                        ),
                        errorWidget: (_, __, ___) => Container(
                          width: 220,
                          height: 150,
                          color: AppColors.surfaceVariant,
                          child:
                              const Icon(Icons.broken_image_outlined),
                        ),
                      ),
                    )
                  : Text(
                      message.content,
                      style: TextStyle(
                        fontFamily: 'Sarabun',
                        fontSize: 14,
                        color: isMe ? Colors.white : AppColors.textPrimary,
                      ),
                    ),
            ),
          ),
          if (isMe) const SizedBox(width: 8),
          if (isMe)
            const Icon(
              Icons.done_rounded,
              size: 14,
              color: AppColors.textHint,
            ),
        ],
      ),
    );
  }
}
