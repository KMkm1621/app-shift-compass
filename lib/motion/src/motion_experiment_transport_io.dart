import 'dart:convert';
import 'dart:io';

/// Mobile / desktop: fire-and-forget POST of one motion A/B event.
Future<void> postMotionEvent(String url, Map<String, Object?> body) async {
  final client = HttpClient()..connectionTimeout = const Duration(seconds: 5);
  try {
    final request = await client.postUrl(Uri.parse(url));
    request.headers.contentType = ContentType.json;
    request.write(jsonEncode(body));
    final response = await request.close();
    await response.drain<void>();
  } catch (_) {
    // Offline or blocked: the session just isn't counted.
  } finally {
    client.close();
  }
}
