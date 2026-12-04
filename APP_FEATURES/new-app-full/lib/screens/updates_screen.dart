import 'package:flutter/material.dart';

import '../data/news_repository.dart';
import '../design/app_theme.dart';
import '../models/news_item.dart';
import '../utils/relative_time.dart';
import '../widgets/empty_state.dart';
import '../widgets/news_card.dart';
import '../widgets/skeleton.dart';
import 'news_detail_screen.dart';

enum _Filter { all, news, events }

/// Chronological "Updates" feed: news + events merged, grouped by month.
/// This is the screen behind the home "News & Updates → See all" link.
class UpdatesScreen extends StatefulWidget {
  const UpdatesScreen({super.key, required this.repository});

  final NewsRepository repository;

  @override
  State<UpdatesScreen> createState() => _UpdatesScreenState();
}

class _UpdatesScreenState extends State<UpdatesScreen> {
  List<FeedItem> _items = const [];
  String? _error;
  bool _loading = true;
  _Filter _filter = _Filter.all;

  @override
  void initState() {
    super.initState();
    _fetch();
  }

  Future<void> _fetch() async {
    try {
      final items = await widget.repository.combined();
      if (!mounted) return;
      setState(() {
        _items = items;
        _loading = false;
        _error = null;
      });
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _error = error.toString();
      });
    }
  }

  Future<void> _reload() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    await _fetch();
  }

  Future<void> _refresh() async {
    try {
      final items = await widget.repository.combined(refresh: true);
      if (!mounted) return;
      setState(() {
        _items = items;
        _error = null;
        _loading = false;
      });
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(error.toString())));
    }
  }

  void _open(FeedItem item) {
    Navigator.of(context)
        .push(MaterialPageRoute(builder: (_) => NewsDetailScreen(item: item)));
  }

  List<FeedItem> get _filtered => switch (_filter) {
        _Filter.all => _items,
        _Filter.news => _items.where((item) => !item.isEvent).toList(),
        _Filter.events => _items.where((item) => item.isEvent).toList(),
      };

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Updates')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
            child: SizedBox(
              width: double.infinity,
              child: SegmentedButton<_Filter>(
                segments: const [
                  ButtonSegment(value: _Filter.all, label: Text('All')),
                  ButtonSegment(value: _Filter.news, label: Text('News')),
                  ButtonSegment(value: _Filter.events, label: Text('Events')),
                ],
                selected: {_filter},
                showSelectedIcon: false,
                onSelectionChanged: (selection) {
                  setState(() => _filter = selection.first);
                },
                style: SegmentedButton.styleFrom(
                  selectedBackgroundColor: AppColors.primary,
                  selectedForegroundColor: Colors.white,
                  foregroundColor: AppColors.inkMuted,
                  textStyle: const TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
          ),
          Expanded(
            child: _loading
                ? const FeedSkeleton()
                : _error != null && _items.isEmpty
                    ? ErrorState(message: _error!, onRetry: _reload)
                    : _buildFeed(),
          ),
        ],
      ),
    );
  }

  Widget _buildFeed() {
    final items = _filtered;
    if (items.isEmpty) {
      return RefreshIndicator(
        onRefresh: _refresh,
        color: AppColors.primary,
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          children: const [
            SizedBox(height: 48),
            EmptyState(
              icon: Icons.event_note_outlined,
              title: 'Nothing here yet',
              message: 'Updates for this filter will appear here.',
            ),
          ],
        ),
      );
    }

    final children = <Widget>[];
    String? currentMonth;
    for (final item in items) {
      final key = monthYear(item.date);
      if (key != currentMonth) {
        if (children.isNotEmpty) children.add(const SizedBox(height: 8));
        children.add(
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Text(key, style: Theme.of(context).textTheme.titleSmall),
          ),
        );
        currentMonth = key;
      }
      children.add(
        Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: NewsCard(item: item, onTap: () => _open(item)),
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: _refresh,
      color: AppColors.primary,
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
        children: children,
      ),
    );
  }
}
