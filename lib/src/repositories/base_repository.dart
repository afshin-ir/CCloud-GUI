import 'package:http/http.dart' as http;

class BaseRepository {
  static const String _apiKey = '4F5A9C3D9A86FA54EACEDDD635185';
  static const String _baseUrl = 'https://server-hi-speed-iran.info/api';
  static const List<String> _helperServers = [
    'https://hostinnegar.com',
    'https://windowsdiba.info',
  ];

  static final http.Client _client = http.Client();
  static const Duration _primaryTimeout = Duration(seconds: 8);
  static const Duration _helperTimeout = Duration(seconds: 5);

  String get apiKey => _apiKey;
  String get baseUrl => _baseUrl;
  List<String> get helperServers => _helperServers;

  Future<String> executeRequest(String primaryUrl) async {
    final primaryUri = Uri.parse(primaryUrl);
    try {
      final response = await _client.get(primaryUri).timeout(_primaryTimeout);
      if (response.statusCode == 200) return response.body;
      throw http.ClientException(
        'Primary server returned HTTP ${response.statusCode}',
        primaryUri,
      );
    } catch (primaryError) {
      final fallbackUris = _helperServers.map((server) {
        final value = primaryUrl.replaceFirst(
          RegExp(r'^https?://[^/]+'),
          server,
        );
        return Uri.parse(value);
      }).toList();

      final attempts = fallbackUris.map((uri) async {
        try {
          final response = await _client.get(uri).timeout(_helperTimeout);
          if (response.statusCode == 200) return response.body;
        } catch (_) {
          // A failed helper must not prevent the other helper from responding.
        }
        return null;
      });

      final results = await Future.wait(attempts);
      for (final result in results) {
        if (result != null) return result;
      }
      throw Exception('All API servers failed. Primary error: $primaryError');
    }
  }
}