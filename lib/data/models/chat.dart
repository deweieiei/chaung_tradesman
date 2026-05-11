class ChatRoom {
  final int    id;
  final String otherName;
  final String? otherAvatar;
  final String? lastMessage;
  final String? lastMessageAt;
  final int    unreadCount;

  ChatRoom({
    required this.id, required this.otherName,
    this.otherAvatar, this.lastMessage,
    this.lastMessageAt, required this.unreadCount,
  });

  factory ChatRoom.fromJson(Map<String, dynamic> j) => ChatRoom(
    id:            j['id'],
    otherName:     j['otherName'] ?? '',
    otherAvatar:   j['otherAvatar'],
    lastMessage:   j['lastMessage'],
    lastMessageAt: j['lastMessageAt'],
    unreadCount:   j['unreadCount'] ?? 0,
  );
}

class ChatMessage {
  final int    id;
  final int    senderId;
  final String content;
  final String? imageUrl;
  final String  createdAt;

  ChatMessage({
    required this.id, required this.senderId,
    required this.content, this.imageUrl,
    required this.createdAt,
  });

  factory ChatMessage.fromJson(Map<String, dynamic> j) => ChatMessage(
    id:        j['id'],
    senderId:  j['senderId'],
    content:   j['content'] ?? '',
    imageUrl:  j['imageUrl'],
    createdAt: j['createdAt'] ?? '',
  );
}
