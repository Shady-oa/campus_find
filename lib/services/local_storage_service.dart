// ─────────────────────────────────────────────────────────────
// services/local_storage_service.dart
// All data persistence lives here. Uses SharedPreferences.
// ─────────────────────────────────────────────────────────────

import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:uuid/uuid.dart';
import '../models/models.dart';

const _uuid = Uuid();

class LocalStorageService {
  // ── Singleton ────────────────────────────────────────────────────────────────
  static final LocalStorageService _instance = LocalStorageService._internal();
  factory LocalStorageService() => _instance;
  LocalStorageService._internal();

  // ── Keys ─────────────────────────────────────────────────────────────────────
  static const _kIsLoggedIn = 'isLoggedIn';
  static const _kUserProfile = 'userProfile';
  static const _kItems = 'items';
  static const _kConversations = 'conversations';
  static const _kMessages = 'messages';
  static const _kNotifications = 'notifications';
  static const _kSeedDone = 'seedDone';

  // ─────────────────────────────────────────────────────────────
  // AUTH
  // ─────────────────────────────────────────────────────────────

  Future<void> setLoggedIn(bool value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_kIsLoggedIn, value);
  }

  Future<bool> isLoggedIn() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_kIsLoggedIn) ?? false;
  }

  Future<void> saveUserProfile(UserProfile profile) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_kUserProfile, jsonEncode(profile.toJson()));
  }

  Future<UserProfile?> getUserProfile() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_kUserProfile);
    if (raw == null) return null;
    return UserProfile.fromJson(jsonDecode(raw));
  }

  Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_kIsLoggedIn);
    await prefs.remove(_kUserProfile);
  }

  // ─────────────────────────────────────────────────────────────
  // ITEMS
  // ─────────────────────────────────────────────────────────────

  Future<List<Item>> getItems() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_kItems);
    if (raw == null) return [];
    final List list = jsonDecode(raw);
    return list.map((e) => Item.fromJson(e)).toList();
  }

  Future<void> saveItems(List<Item> items) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_kItems, jsonEncode(items.map((e) => e.toJson()).toList()));
  }

  Future<void> addItem(Item item) async {
    final items = await getItems();
    items.insert(0, item);
    await saveItems(items);
  }

  Future<void> updateItem(Item updated) async {
    final items = await getItems();
    final idx = items.indexWhere((e) => e.id == updated.id);
    if (idx != -1) items[idx] = updated;
    await saveItems(items);
  }

  Future<void> deleteItem(String id) async {
    final items = await getItems();
    items.removeWhere((e) => e.id == id);
    await saveItems(items);
  }

  // ─────────────────────────────────────────────────────────────
  // CONVERSATIONS
  // ─────────────────────────────────────────────────────────────

  Future<List<ChatConversation>> getConversations() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_kConversations);
    if (raw == null) return [];
    final List list = jsonDecode(raw);
    return list.map((e) => ChatConversation.fromJson(e)).toList();
  }

  Future<void> saveConversations(List<ChatConversation> convs) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
        _kConversations, jsonEncode(convs.map((e) => e.toJson()).toList()));
  }

  Future<ChatConversation> getOrCreateConversation(
      String userId, String userName, String avatar) async {
    final convs = await getConversations();
    final existing = convs.where((c) => c.userId == userId).firstOrNull;
    if (existing != null) return existing;
    final newConv = ChatConversation(
      id: _uuid.v4(),
      userId: userId,
      userName: userName,
      userAvatar: avatar,
      lastMessage: '',
      lastMessageTime: DateTime.now().toIso8601String(),
    );
    convs.add(newConv);
    await saveConversations(convs);
    return newConv;
  }

  // ─────────────────────────────────────────────────────────────
  // MESSAGES
  // ─────────────────────────────────────────────────────────────

  Future<List<ChatMessage>> getMessages(String conversationId) async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString('$_kMessages\_$conversationId');
    if (raw == null) return [];
    final List list = jsonDecode(raw);
    return list.map((e) => ChatMessage.fromJson(e)).toList();
  }

  Future<void> addMessage(ChatMessage message) async {
    final msgs = await getMessages(message.conversationId);
    msgs.add(message);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
        '${_kMessages}_${message.conversationId}',
        jsonEncode(msgs.map((e) => e.toJson()).toList()));

    // Update conversation last message
    final convs = await getConversations();
    final idx = convs.indexWhere((c) => c.id == message.conversationId);
    if (idx != -1) {
      convs[idx].lastMessage = message.text;
      convs[idx].lastMessageTime = message.timestamp;
      await saveConversations(convs);
    }
  }

  // ─────────────────────────────────────────────────────────────
  // NOTIFICATIONS
  // ─────────────────────────────────────────────────────────────

  Future<List<AppNotification>> getNotifications() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_kNotifications);
    if (raw == null) return [];
    final List list = jsonDecode(raw);
    return list.map((e) => AppNotification.fromJson(e)).toList();
  }

  Future<void> saveNotifications(List<AppNotification> notifs) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
        _kNotifications, jsonEncode(notifs.map((e) => e.toJson()).toList()));
  }

  Future<void> addNotification(AppNotification notif) async {
    final notifs = await getNotifications();
    notifs.insert(0, notif);
    await saveNotifications(notifs);
  }

  Future<void> markNotificationRead(String id) async {
    final notifs = await getNotifications();
    final idx = notifs.indexWhere((n) => n.id == id);
    if (idx != -1) {
      notifs[idx].isRead = true;
      await saveNotifications(notifs);
    }
  }

  Future<void> markAllNotificationsRead() async {
    final notifs = await getNotifications();
    for (final n in notifs) {
      n.isRead = true;
    }
    await saveNotifications(notifs);
  }

  // ─────────────────────────────────────────────────────────────
  // SEED DATA  (only runs once)
  // ─────────────────────────────────────────────────────────────

  static const _itemImages = [
    'https://i.pinimg.com/736x/94/86/d5/9486d5631c6a578aab3d057fd5a92cb6.jpg',
    'https://i.pinimg.com/1200x/90/e8/44/90e84406adbfccb1081b59bc783c8148.jpg',
    'https://i.pinimg.com/736x/70/6a/60/706a600d81f0fb3e4fc9674bc82e4c48.jpg',
    'https://i.pinimg.com/1200x/98/86/0a/98860a4deae1ca52180044d5e89e6eef.jpg',
    'https://i.pinimg.com/1200x/f2/db/d9/f2dbd929620e923c53487649a8772db6.jpg',
    'https://i.pinimg.com/1200x/99/de/7a/99de7a31693248c1a9e4dec4c3801341.jpg',
    'https://i.pinimg.com/1200x/14/57/4e/14574e6fd27aadf84f2b681d7ce6764c.jpg',
    'https://i.pinimg.com/1200x/69/3f/73/693f73414ea9c19805bc52726c557276.jpg',
    'https://i.pinimg.com/736x/94/86/d5/9486d5631c6a578aab3d057fd5a92cb6.jpg',
    'https://i.pinimg.com/1200x/90/e8/44/90e84406adbfccb1081b59bc783c8148.jpg',
  ];

  Future<void> seedIfNeeded() async {
    final prefs = await SharedPreferences.getInstance();
    if (prefs.getBool(_kSeedDone) == true) return;

    final now = DateTime.now();
    String ago(int days) =>
        now.subtract(Duration(days: days)).toIso8601String();

    final seedItems = [
      // ── 10 LOST ITEMS ──────────────────────────────────────────
      Item(
        id: _uuid.v4(),
        type: ItemType.lost,
        title: 'Blue HP Laptop',
        description:
            'HP Pavilion 15 inch, blue lid, sticker of a mountain on the back. Lost around Library Block.',
        category: 'Electronics',
        location: 'Library Block',
        datePosted: ago(1),
        dateLostFound: ago(2),
        imageUrl: _itemImages[0],
        postedBy: 'seed_user_1',
        postedByName: 'Alice Mwangi',
      ),
      Item(
        id: _uuid.v4(),
        type: ItemType.lost,
        title: 'Student ID Card',
        description:
            'Kisii University student ID – CS/2021/0042. Lost between Block D and the cafeteria.',
        category: 'Documents',
        location: 'Block D Corridor',
        datePosted: ago(0),
        dateLostFound: ago(0),
        imageUrl: _itemImages[1],
        postedBy: 'seed_user_2',
        postedByName: 'Brian Otieno',
      ),
      Item(
        id: _uuid.v4(),
        type: ItemType.lost,
        title: 'Canon DSLR Camera',
        description:
            'Canon EOS 1500D with kit lens. Black body, has a scratch on the battery door. Photography club member.',
        category: 'Electronics',
        location: 'Media Lab',
        datePosted: ago(3),
        dateLostFound: ago(4),
        imageUrl: _itemImages[2],
        postedBy: 'seed_user_3',
        postedByName: 'Carol Chebet',
      ),
      Item(
        id: _uuid.v4(),
        type: ItemType.lost,
        title: 'Green Backpack',
        description:
            'Olive green Jansport backpack. Contains lecture notes and a calculator. Lost during morning rush.',
        category: 'Bags',
        location: 'Main Gate',
        datePosted: ago(2),
        dateLostFound: ago(2),
        imageUrl: _itemImages[3],
        postedBy: 'seed_user_4',
        postedByName: 'David Kamau',
      ),
      Item(
        id: _uuid.v4(),
        type: ItemType.lost,
        title: 'Scientific Calculator',
        description:
            'Casio FX-991EX Classwiz. Has my name "James" written on the back with a marker.',
        category: 'Stationery',
        location: 'Engineering Lab',
        datePosted: ago(1),
        dateLostFound: ago(1),
        imageUrl: _itemImages[4],
        postedBy: 'seed_user_5',
        postedByName: 'James Omondi',
      ),
      Item(
        id: _uuid.v4(),
        type: ItemType.lost,
        title: 'Black iPhone 13',
        description:
            'iPhone 13 in a black case with a cracked bottom-right corner. Has photos of my family inside.',
        category: 'Electronics',
        location: 'Student Centre',
        datePosted: ago(0),
        dateLostFound: ago(0),
        imageUrl: _itemImages[5],
        postedBy: 'seed_user_6',
        postedByName: 'Faith Wanjiru',
      ),
      Item(
        id: _uuid.v4(),
        type: ItemType.lost,
        title: 'Lab Coat',
        description:
            'White lab coat size M, name "Njeri" stitched on the left chest pocket. Left in Science Block.',
        category: 'Clothing',
        location: 'Science Block',
        datePosted: ago(5),
        dateLostFound: ago(6),
        imageUrl: _itemImages[6],
        postedBy: 'seed_user_7',
        postedByName: 'Grace Njeri',
      ),
      Item(
        id: _uuid.v4(),
        type: ItemType.lost,
        title: 'Prescription Glasses',
        description:
            'Thin silver-frame prescription glasses in a red hard case. Very important to me.',
        category: 'Accessories',
        location: 'Cafeteria',
        datePosted: ago(3),
        dateLostFound: ago(4),
        imageUrl: _itemImages[7],
        postedBy: 'seed_user_8',
        postedByName: 'Henry Simiyu',
      ),
      Item(
        id: _uuid.v4(),
        type: ItemType.lost,
        title: 'USB Flash Drive',
        description:
            '64GB SanDisk Cruzer, red colour. Contains my final year project files. Please help!',
        category: 'Electronics',
        location: 'Computer Lab',
        datePosted: ago(0),
        dateLostFound: ago(0),
        imageUrl: _itemImages[8],
        postedBy: 'seed_user_9',
        postedByName: 'Irene Achieng',
      ),
      Item(
        id: _uuid.v4(),
        type: ItemType.lost,
        title: 'Blue Water Bottle',
        description:
            'Stainless steel 1L blue Thermos bottle. Has a sticker of a panda on it.',
        category: 'Personal Items',
        location: 'Sports Field',
        datePosted: ago(2),
        dateLostFound: ago(2),
        imageUrl: _itemImages[9],
        postedBy: 'seed_user_10',
        postedByName: 'John Mutua',
      ),

      // ── 7 FOUND ITEMS ──────────────────────────────────────────
      Item(
        id: _uuid.v4(),
        type: ItemType.found,
        title: 'Found: Brown Wallet',
        description:
            'Brown leather wallet found near parking lot. Contains cards and some cash. Held at security office.',
        category: 'Accessories',
        location: 'Parking Lot',
        datePosted: ago(0),
        dateLostFound: ago(0),
        imageUrl: _itemImages[0],
        postedBy: 'seed_user_2',
        postedByName: 'Brian Otieno',
      ),
      Item(
        id: _uuid.v4(),
        type: ItemType.found,
        title: 'Found: Samsung Earbuds',
        description:
            'Samsung Galaxy Buds in white case found in Lecture Hall 3 after evening class.',
        category: 'Electronics',
        location: 'Lecture Hall 3',
        datePosted: ago(1),
        dateLostFound: ago(1),
        imageUrl: _itemImages[1],
        postedBy: 'seed_user_3',
        postedByName: 'Carol Chebet',
      ),
      Item(
        id: _uuid.v4(),
        type: ItemType.found,
        title: 'Found: Maths Textbook',
        description:
            'Calculus: Early Transcendentals textbook (8th Ed). Found on bench near Block A.',
        category: 'Books',
        location: 'Block A',
        datePosted: ago(2),
        dateLostFound: ago(2),
        imageUrl: _itemImages[2],
        postedBy: 'seed_user_4',
        postedByName: 'David Kamau',
      ),
      Item(
        id: _uuid.v4(),
        type: ItemType.found,
        title: 'Found: Key Bundle',
        description:
            'Bundle of 4 keys with a green bottle-opener keychain. Found at the gym entrance.',
        category: 'Personal Items',
        location: 'Gymnasium',
        datePosted: ago(0),
        dateLostFound: ago(0),
        imageUrl: _itemImages[3],
        postedBy: 'seed_user_5',
        postedByName: 'James Omondi',
      ),
      Item(
        id: _uuid.v4(),
        type: ItemType.found,
        title: 'Found: Pink Umbrella',
        description:
            'Small pink foldable umbrella found by the main entrance after Tuesday\'s rain.',
        category: 'Accessories',
        location: 'Main Entrance',
        datePosted: ago(3),
        dateLostFound: ago(3),
        imageUrl: _itemImages[4],
        postedBy: 'seed_user_6',
        postedByName: 'Faith Wanjiru',
      ),
      Item(
        id: _uuid.v4(),
        type: ItemType.found,
        title: 'Found: Notebook',
        description:
            'A5 spiral notebook with "Accounting 201" notes. Name "Mary" visible inside cover.',
        category: 'Stationery',
        location: 'Library',
        datePosted: ago(1),
        dateLostFound: ago(1),
        imageUrl: _itemImages[5],
        postedBy: 'seed_user_7',
        postedByName: 'Grace Njeri',
      ),
      Item(
        id: _uuid.v4(),
        type: ItemType.found,
        title: 'Found: Charging Cable',
        description:
            'Apple Lightning cable (1m, white) found on a desk in Computer Lab 2.',
        category: 'Electronics',
        location: 'Computer Lab 2',
        datePosted: ago(0),
        dateLostFound: ago(0),
        imageUrl: _itemImages[6],
        postedBy: 'seed_user_8',
        postedByName: 'Henry Simiyu',
      ),
    ];

    await saveItems(seedItems);

    // Seed notifications
    final seedNotifs = [
      AppNotification(
        id: _uuid.v4(),
        title: 'Welcome to Campus Find!',
        body: 'Report lost items and help others find their belongings.',
        timestamp: now.toIso8601String(),
      ),
      AppNotification(
        id: _uuid.v4(),
        title: 'New Found Item',
        body: 'A Samsung Earbuds was found in Lecture Hall 3.',
        timestamp: now.subtract(const Duration(hours: 2)).toIso8601String(),
      ),
      AppNotification(
        id: _uuid.v4(),
        title: 'Item Matched!',
        body: 'A possible match has been found for your lost item.',
        timestamp: now.subtract(const Duration(hours: 5)).toIso8601String(),
      ),
    ];
    await saveNotifications(seedNotifs);

    await prefs.setBool(_kSeedDone, true);
  }
}
