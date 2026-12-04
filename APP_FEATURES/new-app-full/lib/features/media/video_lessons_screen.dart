import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:webview_flutter/webview_flutter.dart';

import '../../design/app_theme.dart';
import '../../widgets/app_card.dart';

class VideoLesson {
  const VideoLesson({
    required this.title,
    required this.subject,
    required this.duration,
    required this.youtubeId,
  });

  final String title;
  final String subject;
  final String duration;
  final String youtubeId;
}

const demoLessons = <VideoLesson>[
  VideoLesson(
    title: 'JAMB Maths: simultaneous equations',
    subject: 'Mathematics',
    duration: '12:40',
    youtubeId: 'dQw4w9WgXcQ',
  ),
  VideoLesson(
    title: 'English: comprehension strategy',
    subject: 'English Language',
    duration: '09:15',
    youtubeId: 'dQw4w9WgXcQ',
  ),
  VideoLesson(
    title: 'Physics: current electricity basics',
    subject: 'Physics',
    duration: '15:02',
    youtubeId: 'dQw4w9WgXcQ',
  ),
  VideoLesson(
    title: 'Chemistry: mole concept worked examples',
    subject: 'Chemistry',
    duration: '11:28',
    youtubeId: 'dQw4w9WgXcQ',
  ),
];

class VideoLessonsScreen extends StatelessWidget {
  const VideoLessonsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Video lessons')),
      body: ListView.separated(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 28),
        itemCount: demoLessons.length,
        separatorBuilder: (_, __) => const SizedBox(height: 10),
        itemBuilder: (context, index) {
          final lesson = demoLessons[index];
          return AppCard(
            padding: EdgeInsets.zero,
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute(
                builder: (_) => VideoLessonScreen(lesson: lesson),
              ),
            ),
            child: ListTile(
              leading: Container(
                width: 58,
                height: 44,
                decoration: BoxDecoration(
                  color: AppColors.primarySoft,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(
                  Icons.play_arrow_rounded,
                  color: AppColors.primary,
                  size: 28,
                ),
              ),
              title: Text(lesson.title),
              subtitle: Text('${lesson.subject} - ${lesson.duration}'),
              trailing: const Icon(Icons.chevron_right),
            ),
          );
        },
      ),
    );
  }
}

class VideoLessonScreen extends StatefulWidget {
  const VideoLessonScreen({super.key, required this.lesson});

  final VideoLesson lesson;

  @override
  State<VideoLessonScreen> createState() => _VideoLessonScreenState();
}

class _VideoLessonScreenState extends State<VideoLessonScreen> {
  late final WebViewController _controller;

  @override
  void initState() {
    super.initState();
    _controller = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..loadRequest(
        Uri.parse(
          'https://www.youtube.com/embed/${widget.lesson.youtubeId}?autoplay=1',
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.lesson.title),
        actions: [
          IconButton(
            tooltip: 'Open in YouTube',
            onPressed: () => launchUrl(
              Uri.parse('https://youtu.be/${widget.lesson.youtubeId}'),
              mode: LaunchMode.externalApplication,
            ),
            icon: const Icon(Icons.open_in_new),
          ),
        ],
      ),
      body: Column(
        children: [
          AspectRatio(
            aspectRatio: 16 / 9,
            child: WebViewWidget(controller: _controller),
          ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  widget.lesson.title,
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: 4),
                Text(
                  '${widget.lesson.subject} - ${widget.lesson.duration}',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
                const SizedBox(height: 12),
                const Text(
                  'Demo lesson. Replace the YouTube IDs with your own licensed '
                  'video lessons, or use HLS/MP4 with the video_player package.',
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
