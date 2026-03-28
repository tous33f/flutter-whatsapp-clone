import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

enum HomeTab { messages, groups, status }

class ChatMessage {
  ChatMessage({
    required this.id,
    required this.text,
    required this.timestamp,
    required this.isMe,
  });

  final String id;
  final String text;
  final DateTime timestamp;
  final bool isMe;
}

class ChatThread {
  ChatThread({
    required this.id,
    required this.name,
    required this.avatarColor,
    required this.avatarLabel,
    required this.messages,
    required this.unreadCount,
    this.isGroup = false,
    this.isOnline = false,
  });

  final String id;
  final String name;
  final Color avatarColor;
  final String avatarLabel;
  final bool isGroup;
  final bool isOnline;
  final List<ChatMessage> messages;
  int unreadCount;

  ChatMessage get latestMessage => messages.last;
}

class GroupCardModel {
  GroupCardModel({
    required this.id,
    required this.name,
    required this.memberCount,
    required this.summary,
    required this.themeColor,
  });

  final String id;
  final String name;
  final int memberCount;
  final String summary;
  final Color themeColor;
}

class StatusItem {
  StatusItem({
    required this.id,
    required this.name,
    required this.updatedAt,
    required this.color,
    required this.note,
    this.hasNewUpdate = true,
  });

  final String id;
  final String name;
  final String updatedAt;
  final Color color;
  final String note;
  final bool hasNewUpdate;
}

class WhatsAppState extends ChangeNotifier {
  WhatsAppState() : _threads = _seedThreads;

  final List<ChatThread> _threads;
  HomeTab _currentTab = HomeTab.messages;
  String? _selectedChatId;

  HomeTab get currentTab => _currentTab;
  String? get selectedChatId => _selectedChatId;

  List<ChatThread> get messageThreads => List.unmodifiable(_threads);

  ChatThread? get selectedThread {
    if (_selectedChatId == null) {
      return null;
    }
    return _threads.firstWhere((thread) => thread.id == _selectedChatId);
  }

  int get totalUnreadCount => _threads.fold<int>(
        0,
        (sum, thread) => sum + thread.unreadCount,
      );

  List<GroupCardModel> get groups => _groups;

  List<StatusItem> get statuses => _statuses;

  void setCurrentTab(HomeTab tab) {
    if (_currentTab == tab) {
      return;
    }
    _currentTab = tab;
    notifyListeners();
  }

  void openChat(String chatId) {
    _selectedChatId = chatId;
    _currentTab = HomeTab.messages;
    _markThreadRead(chatId);
    notifyListeners();
  }

  void closeChat() {
    if (_selectedChatId == null) {
      return;
    }
    _selectedChatId = null;
    notifyListeners();
  }

  void sendMessage(String chatId, String text) {
    final trimmed = text.trim();
    if (trimmed.isEmpty) {
      return;
    }

    final thread = _threads.firstWhere((item) => item.id == chatId);
    thread.messages.add(
      ChatMessage(
        id: 'out-${DateTime.now().microsecondsSinceEpoch}',
        text: trimmed,
        timestamp: DateTime.now(),
        isMe: true,
      ),
    );
    _sortThreads();
    notifyListeners();
  }

  void markChatAsUnread(String chatId) {
    final thread = _threads.firstWhere((item) => item.id == chatId);
    thread.unreadCount = thread.unreadCount == 0 ? 1 : thread.unreadCount + 1;
    notifyListeners();
  }

  void markChatAsRead(String chatId) {
    final thread = _threads.firstWhere((item) => item.id == chatId);
    if (thread.unreadCount == 0) {
      return;
    }
    thread.unreadCount = 0;
    notifyListeners();
  }

  void _markThreadRead(String chatId) {
    final thread = _threads.firstWhere((item) => item.id == chatId);
    thread.unreadCount = 0;
  }

  void _sortThreads() {
    _threads.sort(
      (left, right) => right.latestMessage.timestamp.compareTo(
        left.latestMessage.timestamp,
      ),
    );
  }
}

final List<GroupCardModel> _groups = [
  GroupCardModel(
    id: 'grp-1',
    name: 'Weekend Football',
    memberCount: 18,
    summary: 'Lineup locked. Turf booked for Sunday at 7 PM.',
    themeColor: const Color(0xFF1FA855),
  ),
  GroupCardModel(
    id: 'grp-2',
    name: 'Product Designers',
    memberCount: 9,
    summary: 'Reviewing message list spacing and dark text contrast.',
    themeColor: const Color(0xFF0B7B6C),
  ),
  GroupCardModel(
    id: 'grp-3',
    name: 'Family Updates',
    memberCount: 12,
    summary: 'Dinner plan moved to Saturday night.',
    themeColor: const Color(0xFFF29F05),
  ),
];

final List<StatusItem> _statuses = [
  StatusItem(
    id: 'status-1',
    name: 'Areeba',
    updatedAt: 'Just now',
    color: const Color(0xFF25D366),
    note: 'At the coffee shop before standup.',
  ),
  StatusItem(
    id: 'status-2',
    name: 'Usman',
    updatedAt: '18 minutes ago',
    color: const Color(0xFF34B7F1),
    note: 'Shipping a new build tonight.',
  ),
  StatusItem(
    id: 'status-3',
    name: 'Travel Squad',
    updatedAt: 'Today, 8:12 AM',
    color: const Color(0xFFF15C4B),
    note: 'Roadtrip snaps from the motorway.',
    hasNewUpdate: false,
  ),
];

final List<ChatThread> _seedThreads = [
  ChatThread(
    id: 'chat-1',
    name: 'Areeba Khan',
    avatarColor: const Color(0xFF128C7E),
    avatarLabel: 'AK',
    unreadCount: 3,
    isOnline: true,
    messages: [
      ChatMessage(
        id: 'm-1',
        text: 'Did you review the home screen spacing?',
        timestamp: DateTime(2026, 3, 28, 8, 45),
        isMe: false,
      ),
      ChatMessage(
        id: 'm-2',
        text: 'Yes, the list feels closer to WhatsApp now.',
        timestamp: DateTime(2026, 3, 28, 8, 48),
        isMe: true,
      ),
      ChatMessage(
        id: 'm-3',
        text: 'Great. Can you also add unread state handling?',
        timestamp: DateTime(2026, 3, 28, 8, 52),
        isMe: false,
      ),
    ],
  ),
  ChatThread(
    id: 'chat-2',
    name: 'Weekend Football',
    avatarColor: const Color(0xFF075E54),
    avatarLabel: 'WF',
    unreadCount: 8,
    isGroup: true,
    messages: [
      ChatMessage(
        id: 'm-4',
        text: 'Bring the blue kits. We are the away side this week.',
        timestamp: DateTime(2026, 3, 28, 7, 58),
        isMe: false,
      ),
    ],
  ),
  ChatThread(
    id: 'chat-3',
    name: 'Bilal Ahmed',
    avatarColor: const Color(0xFFF97316),
    avatarLabel: 'BA',
    unreadCount: 0,
    isOnline: false,
    messages: [
      ChatMessage(
        id: 'm-5',
        text: 'I will send the invoice after lunch.',
        timestamp: DateTime(2026, 3, 28, 7, 22),
        isMe: false,
      ),
      ChatMessage(
        id: 'm-6',
        text: 'Perfect, thanks.',
        timestamp: DateTime(2026, 3, 28, 7, 40),
        isMe: true,
      ),
    ],
  ),
  ChatThread(
    id: 'chat-4',
    name: 'Design Sync',
    avatarColor: const Color(0xFF7C3AED),
    avatarLabel: 'DS',
    unreadCount: 2,
    isGroup: true,
    messages: [
      ChatMessage(
        id: 'm-7',
        text: 'Header icons should stay monochrome on the green app bar.',
        timestamp: DateTime(2026, 3, 27, 23, 10),
        isMe: false,
      ),
    ],
  ),
  ChatThread(
    id: 'chat-5',
    name: 'Mom',
    avatarColor: const Color(0xFFE11D48),
    avatarLabel: 'MM',
    unreadCount: 1,
    isOnline: true,
    messages: [
      ChatMessage(
        id: 'm-8',
        text: 'Pick up some bread on your way home.',
        timestamp: DateTime(2026, 3, 27, 21, 14),
        isMe: false,
      ),
    ],
  ),
];