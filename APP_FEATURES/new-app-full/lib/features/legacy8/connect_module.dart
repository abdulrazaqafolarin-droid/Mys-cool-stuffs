import 'package:flutter/material.dart';

import '../../core/api_client.dart';
import '../../design/app_theme.dart';
import '../../widgets/app_card.dart';
import '../../widgets/empty_state.dart';
import '../../widgets/skeleton.dart';
import 'legacy8_core.dart';

class Friend {
  const Friend({
    required this.id,
    required this.name,
    this.avatar,
    this.lastMessage,
    this.unread = 0,
  });

  final String id;
  final String name;
  final String? avatar;
  final String? lastMessage;
  final int unread;

  factory Friend.fromJson(Map<String, dynamic> json) {
    String pick(List<String> keys) {
      for (final key in keys) {
        final value = json[key];
        if (value != null && value.toString().isNotEmpty) {
          return value.toString();
        }
      }
      return '';
    }

    return Friend(
      id: pick(['id', 'friend_id', 'user_id']).toString(),
      name: pick(['name', 'full_name', 'username']),
      avatar: pick(['avatar', 'image', 'photo']),
      lastMessage: pick(['last_message', 'message']),
      unread: int.tryParse(pick(['unread', 'unread_count'])) ?? 0,
    );
  }
}

class ChatMessage {
  const ChatMessage({
    required this.id,
    required this.body,
    required this.isMine,
    this.createdAt,
  });

  final String id;
  final String body;
  final bool isMine;
  final DateTime? createdAt;

  factory ChatMessage.fromJson(Map<String, dynamic> json) {
    String pick(List<String> keys) {
      for (final key in keys) {
        final value = json[key];
        if (value != null && value.toString().isNotEmpty) {
          return value.toString();
        }
      }
      return '';
    }

    return ChatMessage(
      id: pick(['id', 'message_id']).toString(),
      body: pick(['body', 'message', 'text']),
      isMine: pick(['is_mine', 'mine', 'owner']) == '1',
      createdAt: DateTime.tryParse(pick(['created_at', 'date', 'time'])),
    );
  }
}

class Group {
  const Group({
    required this.id,
    required this.name,
    this.slug,
    this.members,
    this.description,
  });

  final String id;
  final String name;
  final String? slug;
  final int? members;
  final String? description;

  factory Group.fromJson(Map<String, dynamic> json) {
    String pick(List<String> keys) {
      for (final key in keys) {
        final value = json[key];
        if (value != null && value.toString().isNotEmpty) {
          return value.toString();
        }
      }
      return '';
    }

    return Group(
      id: pick(['id', 'group_id']).toString(),
      name: pick(['name', 'title', 'group']),
      slug: pick(['slug', 'group_slug']),
      members: int.tryParse(pick(['members', 'member_count'])) ?? 0,
      description: pick(['description', 'about']),
    );
  }
}

/// Repository for `/api/members/messages`, `/api/groups` and related endpoints.
class ConnectRepository {
  ConnectRepository({required this.api, this.demoMode = false});

  final ApiClient api;
  final bool demoMode;

  Future<List<Friend>> friends() async {
    if (demoMode) return _demoFriends();
    final data = await api.getList(
      Legacy8Endpoints.friends,
      legacyQuery(limit: 50, source: 'mobile'),
    );
    return data
        .whereType<Map>()
        .map((row) => Friend.fromJson(Map<String, dynamic>.from(row)))
        .toList(growable: false);
  }

  Future<List<ChatMessage>> messages(String friendId) async {
    if (demoMode) return _demoMessages();
    final data = await api.getList(
      Legacy8Endpoints.memberMessages,
      legacyQuery(limit: 100, source: 'mobile'),
    );
    return data
        .whereType<Map>()
        .map((row) => ChatMessage.fromJson(Map<String, dynamic>.from(row)))
        .toList(growable: false);
  }

  Future<List<Group>> groups() async {
    if (demoMode) return _demoGroups();
    final data = await api.getList(
      Legacy8Endpoints.memberGroups,
      legacyQuery(limit: 50, source: 'mobile'),
    );
    return data
        .whereType<Map>()
        .map((row) => Group.fromJson(Map<String, dynamic>.from(row)))
        .toList(growable: false);
  }

  static List<Friend> _demoFriends() {
    return const [
      Friend(id: '1', name: 'Grace Mbah', lastMessage: 'Are you studying tonight?', unread: 2),
      Friend(id: '2', name: 'Tunde Akere', lastMessage: 'Sent you the PDF'),
      Friend(id: '3', name: 'Ada Obi', lastMessage: 'Great!', unread: 1),
    ];
  }

  static List<ChatMessage> _demoMessages() {
    return const [
      ChatMessage(id: '1', body: 'Are you studying tonight?', isMine: false),
      ChatMessage(id: '2', body: 'Yes, at 8pm.', isMine: true),
      ChatMessage(id: '3', body: 'Great!', isMine: false),
    ];
  }

  static List<Group> _demoGroups() {
    return const [
      Group(id: '1', name: 'JAMB 2026 study group', members: 240),
      Group(id: '2', name: 'WAEC Physics', members: 120),
      Group(id: '3', name: 'NECO prep', members: 80),
    ];
  }
}

/// Connect screen (`/account/connect`).
class ConnectScreen extends StatefulWidget {
  const ConnectScreen({super.key, required this.repository});

  final ConnectRepository repository;

  @override
  State<ConnectScreen> createState() => _ConnectScreenState();
}

class _ConnectScreenState extends State<ConnectScreen>
    with SingleTickerProviderStateMixin {
  late final TabController _tabs = TabController(length: 2, vsync: this);
  List<Friend>? _friends;
  List<Group>? _groups;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _tabs.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    try {
      final friends = await widget.repository.friends();
      final groups = await widget.repository.groups();
      if (!mounted) return;
      setState(() {
        _friends = friends;
        _groups = groups;
        _error = null;
      });
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _friends = const [];
        _groups = const [];
        _error = error.toString();
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Connect'),
        bottom: TabBar(
          controller: _tabs,
          labelColor: AppColors.primary,
          unselectedLabelColor: AppColors.inkMuted,
          indicatorColor: AppColors.primary,
          tabs: const [
            Tab(text: 'Chats'),
            Tab(text: 'Groups'),
          ],
        ),
      ),
      body: _error != null && (_friends == null || _friends!.isEmpty)
          ? ErrorState(message: _error!, onRetry: _load)
          : TabBarView(
              controller: _tabs,
              children: [
                _friendsView(),
                _groupsView(),
              ],
            ),
    );
  }

  Widget _friendsView() {
    final friends = _friends ?? const [];
    if (friends.isEmpty) {
      return const EmptyState(
        icon: Icons.forum_outlined,
        title: 'No chats yet',
        message: 'Friends will appear here.',
      );
    }
    return ListView.separated(
      padding: const EdgeInsets.all(16),
      itemCount: friends.length,
      separatorBuilder: (_, __) => const SizedBox(height: 12),
      itemBuilder: (context, index) {
        final friend = friends[index];
        return AppCard(
          onTap: () {
            Navigator.of(context).push(
              MaterialPageRoute(
                builder: (_) => ChatMessagesScreen(
                  repository: widget.repository,
                  friend: friend,
                ),
              ),
            );
          },
          child: ListTile(
            contentPadding: EdgeInsets.zero,
            leading: CircleAvatar(
              backgroundColor: AppColors.rose100,
              child: Text(friend.name.isNotEmpty ? friend.name[0] : '?'),
            ),
            title: Text(friend.name),
            subtitle: friend.lastMessage == null
                ? null
                : Text(
                    friend.lastMessage!,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
            trailing: friend.unread > 0
                ? Badge(
                    label: Text('${friend.unread}'),
                    child: const SizedBox.shrink(),
                  )
                : null,
          ),
        );
      },
    );
  }

  Widget _groupsView() {
    final groups = _groups ?? const [];
    if (groups.isEmpty) {
      return const EmptyState(
        icon: Icons.group_outlined,
        title: 'No groups yet',
        message: 'Groups will appear here.',
      );
    }
    return ListView.separated(
      padding: const EdgeInsets.all(16),
      itemCount: groups.length,
      separatorBuilder: (_, __) => const SizedBox(height: 12),
      itemBuilder: (context, index) {
        final group = groups[index];
        return AppCard(
          child: ListTile(
            contentPadding: EdgeInsets.zero,
            title: Text(group.name),
            subtitle: group.members == null
                ? null
                : Text('${group.members} members'),
          ),
        );
      },
    );
  }
}

/// Chat messages screen (`/chats/messages/:friendId`).
class ChatMessagesScreen extends StatefulWidget {
  const ChatMessagesScreen({
    super.key,
    required this.repository,
    required this.friend,
  });

  final ConnectRepository repository;
  final Friend friend;

  @override
  State<ChatMessagesScreen> createState() => _ChatMessagesScreenState();
}

class _ChatMessagesScreenState extends State<ChatMessagesScreen> {
  List<ChatMessage>? _messages;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final messages = await widget.repository.messages(widget.friend.id);
      if (!mounted) return;
      setState(() {
        _messages = messages;
        _error = null;
      });
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _messages = const [];
        _error = error.toString();
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final messages = _messages;
    return Scaffold(
      appBar: AppBar(title: Text(widget.friend.name)),
      body: messages == null && _error == null
          ? const FeedSkeleton()
          : _error != null && (messages == null || messages.isEmpty)
              ? ErrorState(message: _error!, onRetry: _load)
              : messages == null || messages.isEmpty
                  ? const EmptyState(
                      icon: Icons.chat_bubble_outline,
                      title: 'No messages yet',
                      message: 'Say hello to start the conversation.',
                    )
                  : ListView.builder(
                      padding: const EdgeInsets.all(16),
                      itemCount: messages.length,
                      itemBuilder: (context, index) {
                        final message = messages[index];
                        return Align(
                          alignment: message.isMine
                              ? Alignment.centerRight
                              : Alignment.centerLeft,
                          child: Container(
                            margin: const EdgeInsets.only(bottom: 8),
                            padding: const EdgeInsets.symmetric(
                              horizontal: 14,
                              vertical: 10,
                            ),
                            decoration: BoxDecoration(
                              color: message.isMine
                                  ? AppColors.primary
                                  : Theme.of(context)
                                      .colorScheme
                                      .surfaceVariant,
                              borderRadius: BorderRadius.circular(16),
                            ),
                            child: Text(
                              message.body,
                              style: TextStyle(
                                color: message.isMine
                                    ? Colors.white
                                    : Theme.of(context)
                                        .colorScheme
                                        .onSurface,
                              ),
                            ),
                          ),
                        );
                      },
                    ),
    );
  }
}

class ConnectModule {
  ConnectModule._();

  static const String route = Legacy8Routes.connect;

  static Widget screen({required ApiClient api, bool demoMode = false}) {
    return ConnectScreen(
      repository: ConnectRepository(api: api, demoMode: demoMode),
    );
  }
}
