import 'package:flutter/material.dart';

import '../../core/api_client.dart';
import '../../design/app_theme.dart';
import '../../widgets/app_card.dart';
import '../../widgets/empty_state.dart';
import '../../widgets/skeleton.dart';
import 'legacy8_core.dart';

class VideoItem {
  const VideoItem({
    required this.id,
    required this.title,
    this.url,
    this.thumbnail,
    this.subject,
    this.topic,
    this.isPastQuestion = false,
  });

  final String id;
  final String title;
  final String? url;
  final String? thumbnail;
  final String? subject;
  final String? topic;
  final bool isPastQuestion;

  factory VideoItem.fromJson(Map<String, dynamic> json) {
    String pick(List<String> keys) {
      for (final key in keys) {
        final value = json[key];
        if (value != null && value.toString().isNotEmpty) {
          return value.toString();
        }
      }
      return '';
    }

    return VideoItem(
      id: pick(['id', 'video_id']).toString(),
      title: pick(['title', 'name', 'video_title']),
      url: pick(['url', 'video_url', 'file']),
      thumbnail: pick(['thumbnail', 'image', 'poster']),
      subject: pick(['subject', 'subject_name']),
      topic: pick(['topic', 'topic_name']),
      isPastQuestion: pick(['type', 'kind']).toLowerCase().contains('past'),
    );
  }
}

/// Repository for `/api/classroom/videos` and related endpoints.
class VideoRepository {
  VideoRepository({required this.api, this.demoMode = false});

  final ApiClient api;
  final bool demoMode;

  Future<List<VideoItem>> videos({String? subjectId}) async {
    if (demoMode) return _demoVideos();
    final data = await api.getList(
      Legacy8Endpoints.videos,
      legacyQuery(limit: 50, source: 'mobile'),
    );
    return data
        .whereType<Map>()
        .map((row) => VideoItem.fromJson(Map<String, dynamic>.from(row)))
        .toList(growable: false);
  }

  Future<List<VideoItem>> topicVideos(String topicId) async {
    if (demoMode) return _demoTopicVideos();
    final data = await api.getList(
      Legacy8Endpoints.topicQuestions,
      legacyQuery(limit: 50, source: 'mobile'),
    );
    return data
        .whereType<Map>()
        .map((row) => VideoItem.fromJson(Map<String, dynamic>.from(row)))
        .toList(growable: false);
  }

  static List<VideoItem> _demoVideos() {
    return const [
      VideoItem(
        id: '1',
        title: 'Past question walkthrough: 2023 Physics',
        subject: 'Physics',
        isPastQuestion: true,
      ),
      VideoItem(
        id: '2',
        title: 'Past question walkthrough: 2022 Chemistry',
        subject: 'Chemistry',
        isPastQuestion: true,
      ),
      VideoItem(
        id: '3',
        title: 'Topic lesson: Simultaneous equations',
        subject: 'Mathematics',
        topic: 'Algebra',
      ),
    ];
  }

  static List<VideoItem> _demoTopicVideos() {
    return const [
      VideoItem(
        id: '4',
        title: 'Topic lesson: Simultaneous equations',
        subject: 'Mathematics',
        topic: 'Algebra',
      ),
      VideoItem(
        id: '5',
        title: 'Topic lesson: Indices',
        subject: 'Mathematics',
        topic: 'Algebra',
      ),
    ];
  }
}

/// Past-question videos + topic lessons (`/study/video-lessons/:id`).
class VideoLessonsScreen extends StatefulWidget {
  const VideoLessonsScreen({super.key, required this.repository});

  final VideoRepository repository;

  @override
  State<VideoLessonsScreen> createState() => _VideoLessonsScreenState();
}

class _VideoLessonsScreenState extends State<VideoLessonsScreen>
    with SingleTickerProviderStateMixin {
  late final TabController _tabs = TabController(length: 2, vsync: this);
  List<VideoItem>? _items;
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
      final items = await widget.repository.videos();
      if (!mounted) return;
      setState(() {
        _items = items;
        _error = null;
      });
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _items = const [];
        _error = error.toString();
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final items = _items;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Video lessons'),
        bottom: TabBar(
          controller: _tabs,
          labelColor: AppColors.primary,
          unselectedLabelColor: AppColors.inkMuted,
          indicatorColor: AppColors.primary,
          tabs: const [
            Tab(text: 'Past questions'),
            Tab(text: 'Topics'),
          ],
        ),
      ),
      body: items == null && _error == null
          ? const FeedSkeleton()
          : _error != null && (items == null || items.isEmpty)
              ? ErrorState(message: _error!, onRetry: _load)
              : TabBarView(
                  controller: _tabs,
                  children: [
                    _list(
                      items?.where((item) => item.isPastQuestion).toList() ??
                          const [],
                    ),
                    _list(
                      items?.where((item) => !item.isPastQuestion).toList() ??
                          const [],
                    ),
                  ],
                ),
    );
  }

  Widget _list(List<VideoItem> videos) {
    if (videos.isEmpty) {
      return const EmptyState(
        icon: Icons.play_circle_outline,
        title: 'No videos yet',
        message: 'Lessons will appear here.',
      );
    }
    return ListView.separated(
      padding: const EdgeInsets.all(16),
      itemCount: videos.length,
      separatorBuilder: (_, __) => const SizedBox(height: 12),
      itemBuilder: (context, index) {
        final video = videos[index];
        return AppCard(
          child: Row(
            children: [
              Container(
                width: 52,
                height: 52,
                decoration: BoxDecoration(
                  color: AppColors.lavender,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(Icons.play_arrow_rounded),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      video.title,
                      style: Theme.of(context).textTheme.titleSmall,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    if (video.subject?.isNotEmpty ?? false)
                      Text(
                        video.subject!,
                        style: Theme.of(context).textTheme.labelSmall,
                      ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class VideosModule {
  VideosModule._();

  static const String route = Legacy8Routes.videoLessons;

  static Widget screen({required ApiClient api, bool demoMode = false}) {
    return VideoLessonsScreen(
      repository: VideoRepository(api: api, demoMode: demoMode),
    );
  }
}
