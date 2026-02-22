// ─────────────────────────────────────────────────────────────
// models/models.dart  –  All data models for Campus Find
// ─────────────────────────────────────────────────────────────

/// Represents the signed-in user profile.
class UserProfile {
  final String id;
  final String name;
  final String email;
  final String course;
  final String studentId;
  final String avatarUrl;

  const UserProfile({
    required this.id,
    required this.name,
    required this.email,
    required this.course,
    required this.studentId,
    this.avatarUrl =
        'https://i.pinimg.com/736x/46/79/4a/46794a090f4a6fa7c3585cd6d715219e.jpg',
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'email': email,
        'course': course,
        'studentId': studentId,
        'avatarUrl': avatarUrl,
      };

  factory UserProfile.fromJson(Map<String, dynamic> j) => UserProfile(
        id: j['id'],
        name: j['name'],
        email: j['email'],
        course: j['course'],
        studentId: j['studentId'],
        avatarUrl: j['avatarUrl'] ??
            'https://i.pinimg.com/736x/46/79/4a/46794a090f4a6fa7c3585cd6d715219e.jpg',
      );
}

// ─────────────────────────────────────────────────────────────
/// Item type: lost or found.
enum ItemType { lost, found }

/// Claim / verification status.
enum ItemStatus { open, claimed, resolved, appealed }

/// A lost or found item posting.
class Item {
  final String id;
  final ItemType type;
  final String title;
  final String description;
  final String category;
  final String location;
  final String datePosted; // ISO string
  final String dateLostFound;
  final String imageUrl;
  final String? proofImagePath; // local proof of ownership (lost items)
  final String postedBy; // user id
  final String postedByName;
  ItemStatus status;
  String? claimedBy; // user id of claimer
  String? claimNote;
  String? appealNote;

  Item({
    required this.id,
    required this.type,
    required this.title,
    required this.description,
    required this.category,
    required this.location,
    required this.datePosted,
    required this.dateLostFound,
    required this.imageUrl,
    this.proofImagePath,
    required this.postedBy,
    required this.postedByName,
    this.status = ItemStatus.open,
    this.claimedBy,
    this.claimNote,
    this.appealNote,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'type': type.name,
        'title': title,
        'description': description,
        'category': category,
        'location': location,
        'datePosted': datePosted,
        'dateLostFound': dateLostFound,
        'imageUrl': imageUrl,
        'proofImagePath': proofImagePath,
        'postedBy': postedBy,
        'postedByName': postedByName,
        'status': status.name,
        'claimedBy': claimedBy,
        'claimNote': claimNote,
        'appealNote': appealNote,
      };

  factory Item.fromJson(Map<String, dynamic> j) => Item(
        id: j['id'],
        type: ItemType.values.firstWhere((e) => e.name == j['type']),
        title: j['title'],
        description: j['description'],
        category: j['category'],
        location: j['location'],
        datePosted: j['datePosted'],
        dateLostFound: j['dateLostFound'],
        imageUrl: j['imageUrl'],
        proofImagePath: j['proofImagePath'],
        postedBy: j['postedBy'],
        postedByName: j['postedByName'],
        status: ItemStatus.values.firstWhere((e) => e.name == j['status'],
            orElse: () => ItemStatus.open),
        claimedBy: j['claimedBy'],
        claimNote: j['claimNote'],
        appealNote: j['appealNote'],
      );
}

// ─────────────────────────────────────────────────────────────
/// A chat conversation between two users.
class ChatConversation {
  final String id;
  final String userId; // other user's id
  final String userName;
  final String userAvatar;
  String lastMessage;
  String lastMessageTime;
  int unreadCount;

  ChatConversation({
    required this.id,
    required this.userId,
    required this.userName,
    required this.userAvatar,
    required this.lastMessage,
    required this.lastMessageTime,
    this.unreadCount = 0,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'userId': userId,
        'userName': userName,
        'userAvatar': userAvatar,
        'lastMessage': lastMessage,
        'lastMessageTime': lastMessageTime,
        'unreadCount': unreadCount,
      };

  factory ChatConversation.fromJson(Map<String, dynamic> j) => ChatConversation(
        id: j['id'],
        userId: j['userId'],
        userName: j['userName'],
        userAvatar: j['userAvatar'] ??
            'https://i.pinimg.com/736x/46/79/4a/46794a090f4a6fa7c3585cd6d715219e.jpg',
        lastMessage: j['lastMessage'],
        lastMessageTime: j['lastMessageTime'],
        unreadCount: j['unreadCount'] ?? 0,
      );
}

// ─────────────────────────────────────────────────────────────
/// A single chat message.
class ChatMessage {
  final String id;
  final String conversationId;
  final String senderId;
  final String text;
  final String timestamp;
  final bool isMe;

  const ChatMessage({
    required this.id,
    required this.conversationId,
    required this.senderId,
    required this.text,
    required this.timestamp,
    required this.isMe,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'conversationId': conversationId,
        'senderId': senderId,
        'text': text,
        'timestamp': timestamp,
        'isMe': isMe,
      };

  factory ChatMessage.fromJson(Map<String, dynamic> j) => ChatMessage(
        id: j['id'],
        conversationId: j['conversationId'],
        senderId: j['senderId'],
        text: j['text'],
        timestamp: j['timestamp'],
        isMe: j['isMe'] ?? false,
      );
}

// ─────────────────────────────────────────────────────────────
/// An in-app notification.
class AppNotification {
  final String id;
  final String title;
  final String body;
  final String timestamp;
  bool isRead;

  AppNotification({
    required this.id,
    required this.title,
    required this.body,
    required this.timestamp,
    this.isRead = false,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'body': body,
        'timestamp': timestamp,
        'isRead': isRead,
      };

  factory AppNotification.fromJson(Map<String, dynamic> j) => AppNotification(
        id: j['id'],
        title: j['title'],
        body: j['body'],
        timestamp: j['timestamp'],
        isRead: j['isRead'] ?? false,
      );
}
