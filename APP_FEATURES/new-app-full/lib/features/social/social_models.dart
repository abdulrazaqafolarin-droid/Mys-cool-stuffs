import 'package:flutter/material.dart';

class ChatMessage {
  ChatMessage({
    required this.id,
    required this.text,
    required this.mine,
    required this.time,
  });

  final String id;
  final String text;
  final bool mine;
  final DateTime time;
}

class ChatThread {
  ChatThread({
    required this.id,
    required this.name,
    required this.lastMessage,
    required this.updatedAt,
    this.unread = 0,
    this.messages = const [],
    this.color = const Color(0xFFD32F2F),
  });

  final String id;
  final String name;
  final String lastMessage;
  final DateTime updatedAt;
  final int unread;
  final List<ChatMessage> messages;
  final Color color;

  String get initials {
    final parts =
        name.split(RegExp(r'\s+')).where((p) => p.isNotEmpty).toList();
    if (parts.isEmpty) return '?';
    if (parts.length == 1) return parts.first.substring(0, 1).toUpperCase();
    return (parts.first.substring(0, 1) + parts.last.substring(0, 1))
        .toUpperCase();
  }
}

class LeaderboardEntry {
  const LeaderboardEntry({
    required this.rank,
    required this.name,
    required this.points,
    required this.exams,
    required this.jambScore,
    this.tier = LeaderboardTier.bronze,
  });

  final int rank;
  final String name;
  final int points;
  final int exams;
  final int jambScore;
  final LeaderboardTier tier;
}

enum LeaderboardTier { gold, silver, bronze }

extension LeaderboardTierX on LeaderboardTier {
  String get label {
    switch (this) {
      case LeaderboardTier.gold:
        return 'Gold';
      case LeaderboardTier.silver:
        return 'Silver';
      case LeaderboardTier.bronze:
        return 'Bronze';
    }
  }

  Color get color {
    switch (this) {
      case LeaderboardTier.gold:
        return const Color(0xFFF9A825);
      case LeaderboardTier.silver:
        return const Color(0xFF9E9E9E);
      case LeaderboardTier.bronze:
        return const Color(0xFFA1887F);
    }
  }
}

List<ChatThread> demoThreads() {
  final now = DateTime.now();
  return [
    ChatThread(
      id: 't1',
      name: 'JAMB 2026 Group',
      lastMessage: 'Has anyone registered for the mock exam?',
      updatedAt: now.subtract(const Duration(minutes: 8)),
      unread: 3,
      color: const Color(0xFF5E35B1),
      messages: [
        ChatMessage(
          id: 'm1',
          text: 'Has anyone registered for the mock exam?',
          mine: false,
          time: now.subtract(const Duration(minutes: 8)),
        ),
        ChatMessage(
          id: 'm2',
          text: 'Yes, I registered yesterday.',
          mine: true,
          time: now.subtract(const Duration(minutes: 7)),
        ),
        ChatMessage(
          id: 'm3',
          text: 'The deadline is close. Check the news tab.',
          mine: false,
          time: now.subtract(const Duration(minutes: 6)),
        ),
      ],
    ),
    ChatThread(
      id: 't2',
      name: 'Study Buddies',
      lastMessage: 'Let us revise Physics at 7pm.',
      updatedAt: now.subtract(const Duration(hours: 2)),
      unread: 1,
      color: const Color(0xFF2E7D32),
      messages: [
        ChatMessage(
          id: 'm4',
          text: 'Let us revise Physics at 7pm.',
          mine: false,
          time: now.subtract(const Duration(hours: 2)),
        ),
      ],
    ),
    ChatThread(
      id: 't3',
      name: 'MySchool Support',
      lastMessage: 'Your activation was successful.',
      updatedAt: now.subtract(const Duration(days: 1)),
      color: const Color(0xFFD32F2F),
      messages: [
        ChatMessage(
          id: 'm5',
          text: 'Your activation was successful.',
          mine: false,
          time: now.subtract(const Duration(days: 1)),
        ),
      ],
    ),
  ];
}

const demoLeaderboard = <LeaderboardEntry>[
  LeaderboardEntry(
    rank: 1,
    name: 'Amina O.',
    points: 2480,
    exams: 31,
    jambScore: 372,
    tier: LeaderboardTier.gold,
  ),
  LeaderboardEntry(
    rank: 2,
    name: 'Chinedu K.',
    points: 2315,
    exams: 28,
    jambScore: 365,
    tier: LeaderboardTier.gold,
  ),
  LeaderboardEntry(
    rank: 3,
    name: 'Fatima S.',
    points: 2190,
    exams: 27,
    jambScore: 359,
    tier: LeaderboardTier.silver,
  ),
  LeaderboardEntry(
    rank: 4,
    name: 'Tunde A.',
    points: 1980,
    exams: 24,
    jambScore: 348,
    tier: LeaderboardTier.silver,
  ),
  LeaderboardEntry(
    rank: 5,
    name: 'Grace E.',
    points: 1845,
    exams: 22,
    jambScore: 340,
    tier: LeaderboardTier.bronze,
  ),
  LeaderboardEntry(
    rank: 6,
    name: 'Ibrahim M.',
    points: 1700,
    exams: 20,
    jambScore: 332,
    tier: LeaderboardTier.bronze,
  ),
  LeaderboardEntry(
    rank: 7,
    name: 'Blessing U.',
    points: 1610,
    exams: 19,
    jambScore: 327,
    tier: LeaderboardTier.bronze,
  ),
];
