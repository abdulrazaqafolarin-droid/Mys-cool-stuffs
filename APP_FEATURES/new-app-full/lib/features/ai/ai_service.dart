import 'dart:convert';

import 'package:http/http.dart' as http;

import '../../core/app_config.dart';

abstract class AiService {
  Future<String> ask(String prompt);
}

/// Offline tutor used in demo mode.
class DemoAiService implements AiService {
  @override
  Future<String> ask(String prompt) async {
    await Future<void>.delayed(const Duration(milliseconds: 700));
    final text = prompt.toLowerCase();
    if (text.contains('jamb') || text.contains('score')) {
      return 'Your JAMB score is calculated as round(correct / total x 400). '
          'A full exam has 60 English questions plus 40 from your other '
          'subjects and lasts 2 hours.';
    }
    if (text.contains('math') || text.contains('algebra')) {
      return 'For algebra, isolate the unknown step by step. In the demo app '
          'the maths renderer is a plain-text fallback; connect '
          '`flutter_math_fork` for full LaTeX support.';
    }
    if (text.contains('news') || text.contains('update')) {
      return 'Open the News tab for the latest posts and events. The feed '
          'uses /api/blog and /api/events, and articles open in-app.';
    }
    return 'This is the demo AI tutor. Add your AI provider endpoint and key '
        'to `HttpAiService` to receive real answers. You asked: "$prompt".';
  }
}

/// Configurable HTTP adapter. Set [endpoint] to your own proxy; never ship a
/// provider secret in the mobile app.
class HttpAiService implements AiService {
  HttpAiService({
    this.endpoint = '${AppConfig.baseUrl}/api/ai/ask',
    http.Client? client,
  }) : _client = client ?? http.Client();

  final String endpoint;
  final http.Client _client;

  @override
  Future<String> ask(String prompt) async {
    final response = await _client
        .post(
          Uri.parse(endpoint),
          headers: const {'Content-Type': 'application/json'},
          body: jsonEncode({'question': prompt, 'source': AppConfig.source}),
        )
        .timeout(AppConfig.requestTimeout);
    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw Exception('AI server returned ${response.statusCode}.');
    }
    final decoded = jsonDecode(response.body);
    if (decoded is Map) {
      final data = decoded['data'];
      if (data is Map && data['answer'] != null) {
        return data['answer'].toString();
      }
      if (decoded['answer'] != null) return decoded['answer'].toString();
      if (decoded['message'] != null) return decoded['message'].toString();
    }
    return decoded.toString();
  }
}
