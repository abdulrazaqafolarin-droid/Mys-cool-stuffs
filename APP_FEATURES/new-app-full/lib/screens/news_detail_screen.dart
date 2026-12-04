import 'package:flutter/material.dart';
import 'package:share_plus/share_plus.dart';
import 'package:webview_flutter/webview_flutter.dart';

import '../design/app_theme.dart';
import '../models/news_item.dart';
import '../widgets/empty_state.dart';

/// In-app article reader. The new app ships `flutter_inappwebview` /
/// `webview_flutter` and appends `view_source=mobile` to CMS URLs; this screen
/// reproduces that behaviour with `webview_flutter`.
class NewsDetailScreen extends StatefulWidget {
  const NewsDetailScreen({super.key, required this.item});

  final FeedItem item;

  @override
  State<NewsDetailScreen> createState() => _NewsDetailScreenState();
}

class _NewsDetailScreenState extends State<NewsDetailScreen> {
  WebViewController? _controller;
  bool _loading = true;
  bool _hasError = false;

  @override
  void initState() {
    super.initState();
    if (widget.item.url.isNotEmpty) _configureWebView();
  }

  void _configureWebView() {
    final uri = _withSource(widget.item.url);
    _controller = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..setBackgroundColor(Colors.white)
      ..setNavigationDelegate(
        NavigationDelegate(
          onPageStarted: (_) {
            if (!mounted) return;
            setState(() {
              _loading = true;
              _hasError = false;
            });
          },
          onPageFinished: (_) {
            if (!mounted) return;
            setState(() => _loading = false);
          },
          onWebResourceError: (_) {
            if (!mounted) return;
            setState(() {
              _loading = false;
              _hasError = true;
            });
          },
        ),
      )
      ..loadRequest(uri);
  }

  Uri _withSource(String rawUrl) {
    final uri = Uri.tryParse(rawUrl);
    if (uri == null) return Uri.parse(rawUrl);
    return uri.replace(
      queryParameters: {...uri.queryParameters, 'view_source': 'mobile'},
    );
  }

  Future<void> _share() async {
    await Share.share(
      '${widget.item.title}\n${widget.item.url}',
      subject: widget.item.title,
    );
  }

  @override
  Widget build(BuildContext context) {
    final controller = _controller;
    return Scaffold(
      appBar: AppBar(
        title: Text(
          widget.item.title,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        actions: [
          IconButton(
            onPressed: widget.item.url.isEmpty ? null : _share,
            icon: const Icon(Icons.share_outlined),
            tooltip: 'Share',
          ),
        ],
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(2),
          child: _loading
              ? const LinearProgressIndicator(
                  minHeight: 2,
                  color: AppColors.primary,
                  backgroundColor: AppColors.rose100,
                )
              : const SizedBox(height: 2),
        ),
      ),
      body: controller == null
          ? const EmptyState(
              icon: Icons.link_off_rounded,
              title: 'Article unavailable',
              message: 'This post does not have a readable URL.',
            )
          : _hasError
              ? ErrorState(
                  message:
                      'The article could not be loaded. Check your connection.',
                  onRetry: () {
                    setState(() => _hasError = false);
                    controller.reload();
                  },
                )
              : WebViewWidget(controller: controller),
    );
  }
}
