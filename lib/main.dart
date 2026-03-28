import 'package:flutter/material.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  // This widget is the root of your application.
  @override
  Widget build(BuildContext context) {
    import 'package:flutter/material.dart';
    import 'package:provider/provider.dart';

    import 'app_state.dart';

    void main() {
      runApp(
        ChangeNotifierProvider(
          create: (_) => WhatsAppState(),
          child: const MyApp(),
        ),
      );
    }

    class MyApp extends StatelessWidget {
      const MyApp({super.key});

      @override
      Widget build(BuildContext context) {
        return MaterialApp(
          debugShowCheckedModeBanner: false,
          title: 'WhatsApp Clone',
          theme: ThemeData(
            scaffoldBackgroundColor: const Color(0xFFF4F7F6),
            colorScheme: ColorScheme.fromSeed(
              seedColor: const Color(0xFF128C7E),
              primary: const Color(0xFF128C7E),
              secondary: const Color(0xFF25D366),
              surface: Colors.white,
            ),
            useMaterial3: true,
            appBarTheme: const AppBarTheme(
              backgroundColor: Color(0xFF128C7E),
              foregroundColor: Colors.white,
              centerTitle: false,
            ),
          ),
          home: const AppView(),
        );
      }
    }

    class AppView extends StatelessWidget {
      const AppView({super.key});

      @override
      Widget build(BuildContext context) {
        return Consumer<WhatsAppState>(
          builder: (context, appState, _) {
            if (appState.selectedThread != null) {
              return ChatScreen(thread: appState.selectedThread!);
            }
            return const HomeScreen();
          },
        );
      }
    }

    class HomeScreen extends StatelessWidget {
      const HomeScreen({super.key});

      @override
      Widget build(BuildContext context) {
        return Consumer<WhatsAppState>(
          builder: (context, appState, _) {
            return Scaffold(
              appBar: AppBar(
                title: const Text(
                  'WhatsApp',
                  style: TextStyle(fontWeight: FontWeight.w700),
                ),
                actions: [
                  Center(
                    child: Container(
                      margin: const EdgeInsets.only(right: 8),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.14),
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: Text(
                        '${appState.totalUnreadCount} unread',
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                  IconButton(
                    onPressed: () {},
                    icon: const Icon(Icons.camera_alt_outlined),
                  ),
                  IconButton(
                    onPressed: () {},
                    icon: const Icon(Icons.search),
                  ),
                ],
                bottom: PreferredSize(
                  preferredSize: const Size.fromHeight(72),
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                    child: TabSwitcher(currentTab: appState.currentTab),
                  ),
                ),
              ),
              body: Column(
                children: [
                  const _HomeHeroCard(),
                  Expanded(
                    child: AnimatedSwitcher(
                      duration: const Duration(milliseconds: 220),
                      child: switch (appState.currentTab) {
                        HomeTab.messages => const MessagesScreen(key: ValueKey('messages')),
                        HomeTab.groups => const GroupsScreen(key: ValueKey('groups')),
                        HomeTab.status => const StatusScreen(key: ValueKey('status')),
                      },
                    ),
                  ),
                ],
              ),
              floatingActionButton: FloatingActionButton(
                onPressed: () {},
                backgroundColor: const Color(0xFF25D366),
                foregroundColor: const Color(0xFF053126),
                child: Icon(
                  switch (appState.currentTab) {
                    HomeTab.messages => Icons.chat,
                    HomeTab.groups => Icons.groups,
                    HomeTab.status => Icons.add_a_photo,
                  },
                ),
              ),
            );
          },
        );
      }
    }

    class TabSwitcher extends StatelessWidget {
      const TabSwitcher({super.key, required this.currentTab});

      final HomeTab currentTab;

      @override
      Widget build(BuildContext context) {
        final tabs = [
          (HomeTab.messages, 'Messages'),
          (HomeTab.groups, 'Groups'),
          (HomeTab.status, 'Status'),
        ];

        return Container(
          padding: const EdgeInsets.all(6),
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.13),
            borderRadius: BorderRadius.circular(20),
          ),
          child: Row(
            children: tabs.map((entry) {
              final selected = entry.$1 == currentTab;
              return Expanded(
                child: GestureDetector(
                  onTap: () => context.read<WhatsAppState>().setCurrentTab(entry.$1),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 180),
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    decoration: BoxDecoration(
                      color: selected ? Colors.white : Colors.transparent,
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Text(
                      entry.$2,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: selected
                            ? const Color(0xFF0A5F54)
                            : Colors.white,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
        );
      }
    }

    class MessagesScreen extends StatelessWidget {
      const MessagesScreen({super.key});

      @override
      Widget build(BuildContext context) {
        final threads = context.watch<WhatsAppState>().messageThreads;

        return ListView.separated(
          key: const PageStorageKey('messages-list'),
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
          itemCount: threads.length,
          separatorBuilder: (_, _) => const SizedBox(height: 10),
          itemBuilder: (context, index) {
            final thread = threads[index];
            return MessageListTile(thread: thread);
          },
        );
      }
    }

    class MessageListTile extends StatelessWidget {
      const MessageListTile({super.key, required this.thread});

      final ChatThread thread;

      @override
      Widget build(BuildContext context) {
        final appState = context.read<WhatsAppState>();
        final latest = thread.latestMessage;

        return Material(
          color: Colors.white,
          borderRadius: BorderRadius.circular(24),
          child: InkWell(
            borderRadius: BorderRadius.circular(24),
            onTap: () => appState.openChat(thread.id),
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Row(
                children: [
                  _AvatarBubble(
                    label: thread.avatarLabel,
                    color: thread.avatarColor,
                    hasRing: thread.unreadCount > 0,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                thread.name,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                            Text(
                              _formatHomeTimestamp(latest.timestamp),
                              style: TextStyle(
                                color: thread.unreadCount > 0
                                    ? const Color(0xFF128C7E)
                                    : const Color(0xFF758089),
                                fontWeight: thread.unreadCount > 0
                                    ? FontWeight.w700
                                    : FontWeight.w500,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 6),
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                latest.text,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  color: const Color(0xFF52606B),
                                  fontWeight: thread.unreadCount > 0
                                      ? FontWeight.w600
                                      : FontWeight.w400,
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            if (thread.unreadCount > 0)
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 10,
                                  vertical: 6,
                                ),
                                decoration: BoxDecoration(
                                  color: const Color(0xFF25D366),
                                  borderRadius: BorderRadius.circular(999),
                                ),
                                child: Text(
                                  '${thread.unreadCount}',
                                  style: const TextStyle(
                                    color: Color(0xFF053126),
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                              ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  PopupMenuButton<String>(
                    onSelected: (value) {
                      if (value == 'read') {
                        appState.markChatAsRead(thread.id);
                      } else if (value == 'unread') {
                        appState.markChatAsUnread(thread.id);
                      }
                    },
                    itemBuilder: (context) => [
                      const PopupMenuItem(
                        value: 'unread',
                        child: Text('Mark as unread'),
                      ),
                      const PopupMenuItem(
                        value: 'read',
                        child: Text('Mark as read'),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        );
      }
    }

    class GroupsScreen extends StatelessWidget {
      const GroupsScreen({super.key});

      @override
      Widget build(BuildContext context) {
        final groups = context.watch<WhatsAppState>().groups;

        return ListView(
          key: const PageStorageKey('groups-list'),
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
          children: [
            const _SectionIntro(
              title: 'Your communities',
              subtitle: 'Pinned groups and active conversations in one place.',
            ),
            const SizedBox(height: 8),
            ...groups.map(
              (group) => Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: Container(
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(24),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          CircleAvatar(
                            backgroundColor: group.themeColor,
                            foregroundColor: Colors.white,
                            child: const Icon(Icons.groups_2_outlined),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  group.name,
                                  style: const TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                Text(
                                  '${group.memberCount} members',
                                  style: const TextStyle(color: Color(0xFF66737F)),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 14),
                      Text(
                        group.summary,
                        style: const TextStyle(
                          color: Color(0xFF42515C),
                          height: 1.35,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        );
      }
    }

    class StatusScreen extends StatelessWidget {
      const StatusScreen({super.key});

      @override
      Widget build(BuildContext context) {
        final statuses = context.watch<WhatsAppState>().statuses;

        return ListView(
          key: const PageStorageKey('status-list'),
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
          children: [
            const _SectionIntro(
              title: 'Recent updates',
              subtitle: 'Status rings and temporary updates from your contacts.',
            ),
            const SizedBox(height: 8),
            ...statuses.map(
              (status) => Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(24),
                  ),
                  child: Row(
                    children: [
                      _AvatarBubble(
                        label: status.name.substring(0, 1).toUpperCase(),
                        color: status.color,
                        hasRing: status.hasNewUpdate,
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              status.name,
                              style: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              status.note,
                              style: const TextStyle(color: Color(0xFF52606B)),
                            ),
                          ],
                        ),
                      ),
                      Text(
                        status.updatedAt,
                        style: const TextStyle(color: Color(0xFF758089)),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        );
      }
    }

    class ChatScreen extends StatefulWidget {
      const ChatScreen({super.key, required this.thread});

      final ChatThread thread;

      @override
      State<ChatScreen> createState() => _ChatScreenState();
    }

    class _ChatScreenState extends State<ChatScreen> {
      late final TextEditingController _controller;

      @override
      void initState() {
        super.initState();
        _controller = TextEditingController();
      }

      @override
      void dispose() {
        _controller.dispose();
        super.dispose();
      }

      void _send() {
        context.read<WhatsAppState>().sendMessage(widget.thread.id, _controller.text);
        _controller.clear();
      }

      @override
      Widget build(BuildContext context) {
        return Consumer<WhatsAppState>(
          builder: (context, appState, _) {
            final thread = appState.selectedThread ?? widget.thread;

            return Scaffold(
              backgroundColor: const Color(0xFFE8DDD2),
              appBar: AppBar(
                leading: IconButton(
                  onPressed: () => context.read<WhatsAppState>().closeChat(),
                  icon: const Icon(Icons.arrow_back),
                ),
                titleSpacing: 0,
                title: Row(
                  children: [
                    _AvatarBubble(
                      label: thread.avatarLabel,
                      color: thread.avatarColor,
                    ),
                    const SizedBox(width: 12),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(thread.name),
                        Text(
                          thread.isOnline ? 'online' : 'tap back to home',
                          style: const TextStyle(fontSize: 12),
                        ),
                      ],
                    ),
                  ],
                ),
                actions: const [
                  Icon(Icons.videocam_outlined),
                  SizedBox(width: 18),
                  Icon(Icons.call_outlined),
                  SizedBox(width: 18),
                ],
              ),
              body: SafeArea(
                child: Column(
                  children: [
                    Expanded(
                      child: ListView.builder(
                        reverse: true,
                        padding: const EdgeInsets.fromLTRB(16, 16, 16, 12),
                        itemCount: thread.messages.length,
                        itemBuilder: (context, index) {
                          final message = thread.messages[
                              thread.messages.length - 1 - index];
                          return Align(
                            alignment: message.isMe
                                ? Alignment.centerRight
                                : Alignment.centerLeft,
                            child: Container(
                              constraints: const BoxConstraints(maxWidth: 300),
                              margin: const EdgeInsets.only(bottom: 10),
                              padding: const EdgeInsets.fromLTRB(14, 10, 14, 10),
                              decoration: BoxDecoration(
                                color: message.isMe
                                    ? const Color(0xFFD9FDD3)
                                    : Colors.white,
                                borderRadius: BorderRadius.circular(18),
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.end,
                                children: [
                                  Text(
                                    message.text,
                                    style: const TextStyle(
                                      color: Color(0xFF0F1A20),
                                      height: 1.35,
                                    ),
                                  ),
                                  const SizedBox(height: 6),
                                  Text(
                                    _formatChatTimestamp(message.timestamp),
                                    style: const TextStyle(
                                      color: Color(0xFF667781),
                                      fontSize: 11,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
                      child: Row(
                        children: [
                          Expanded(
                            child: Container(
                              padding: const EdgeInsets.symmetric(horizontal: 14),
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(28),
                              ),
                              child: Row(
                                children: [
                                  const Icon(
                                    Icons.emoji_emotions_outlined,
                                    color: Color(0xFF667781),
                                  ),
                                  const SizedBox(width: 10),
                                  Expanded(
                                    child: TextField(
                                      controller: _controller,
                                      onSubmitted: (_) => _send(),
                                      decoration: const InputDecoration(
                                        border: InputBorder.none,
                                        hintText: 'Message',
                                      ),
                                    ),
                                  ),
                                  const Icon(
                                    Icons.attach_file,
                                    color: Color(0xFF667781),
                                  ),
                                ],
                              ),
                            ),
                          ),
                          const SizedBox(width: 10),
                          FloatingActionButton.small(
                            heroTag: 'send-message-button',
                            onPressed: _send,
                            backgroundColor: const Color(0xFF128C7E),
                            foregroundColor: Colors.white,
                            child: const Icon(Icons.send),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      }
    }

    class _HomeHeroCard extends StatelessWidget {
      const _HomeHeroCard();

      @override
      Widget build(BuildContext context) {
        final unread = context.watch<WhatsAppState>().totalUnreadCount;

        return Container(
          margin: const EdgeInsets.fromLTRB(16, 14, 16, 10),
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [Color(0xFFDCF8C6), Color(0xFFE7F6EF)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(28),
          ),
          child: Row(
            children: [
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Pinned inbox',
                      style: TextStyle(
                        color: Color(0xFF0A5F54),
                        fontWeight: FontWeight.w800,
                        fontSize: 18,
                      ),
                    ),
                    SizedBox(height: 8),
                    Text(
                      'Unread counters update through provider state when you open chats or mark them unread.',
                      style: TextStyle(
                        color: Color(0xFF25433D),
                        height: 1.35,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 14),
              Container(
                width: 72,
                height: 72,
                decoration: BoxDecoration(
                  color: const Color(0xFF128C7E),
                  borderRadius: BorderRadius.circular(24),
                ),
                child: Center(
                  child: Text(
                    '$unread',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 26,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      }
    }

    class _SectionIntro extends StatelessWidget {
      const _SectionIntro({required this.title, required this.subtitle});

      final String title;
      final String subtitle;

      @override
      Widget build(BuildContext context) {
        return Padding(
          padding: const EdgeInsets.only(bottom: 6),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w800,
                  color: Color(0xFF0F1A20),
                ),
              ),
              const SizedBox(height: 4),
              Text(
                subtitle,
                style: const TextStyle(color: Color(0xFF66737F)),
              ),
            ],
          ),
        );
      }
    }

    class _AvatarBubble extends StatelessWidget {
      const _AvatarBubble({
        required this.label,
        required this.color,
        this.hasRing = false,
      });

      final String label;
      final Color color;
      final bool hasRing;

      @override
      Widget build(BuildContext context) {
        return Container(
          padding: const EdgeInsets.all(2),
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            border: hasRing
                ? Border.all(color: const Color(0xFF25D366), width: 2.5)
                : null,
          ),
          child: CircleAvatar(
            radius: 26,
            backgroundColor: color,
            foregroundColor: Colors.white,
            child: Text(
              label,
              style: const TextStyle(fontWeight: FontWeight.w700),
            ),
          ),
        );
      }
    }

    String _formatHomeTimestamp(DateTime timestamp) {
      final hour = timestamp.hour % 12 == 0 ? 12 : timestamp.hour % 12;
      final minute = timestamp.minute.toString().padLeft(2, '0');
      final suffix = timestamp.hour >= 12 ? 'PM' : 'AM';
      return '$hour:$minute $suffix';
    }

    String _formatChatTimestamp(DateTime timestamp) {
      final minute = timestamp.minute.toString().padLeft(2, '0');
      return '${timestamp.hour}:$minute';
    }
          //
          // TRY THIS: Invoke "debug painting" (choose the "Toggle Debug Paint"
          // action in the IDE, or press "p" in the console), to see the
          // wireframe for each widget.
          mainAxisAlignment: .center,
          children: [
            const Text('You have pushed the button this many times:'),
            Text(
              '$_counter',
              style: Theme.of(context).textTheme.headlineMedium,
            ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _incrementCounter,
        tooltip: 'Increment',
        child: const Icon(Icons.add),
      ),
    );
  }
}
