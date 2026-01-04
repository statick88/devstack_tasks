// lib/data/local/web_stubs.dart
// Stub implementations for web platform

// Stub for path_provider
Future<String> getApplicationDocumentsDirectory() async {
  return '/'; // Not used on web
}

// Stub for path
class p {
  static String join(String part1, String part2) {
    return '$part1/$part2'; // Simple join for web
  }
}
