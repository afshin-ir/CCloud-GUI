import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/tv_channel.dart';

class TvRepository {
  // TVGarden's original dataset was archived and its maintained successor is
  // Famelack's public dataset.
  static const String _baseUrl =
      'https://raw.githubusercontent.com/famelack/famelack-data/main/tv';

  static const Duration _requestTimeout = Duration(seconds: 20);

  /// Fetch all countries metadata from the maintained Famelack dataset.
  Future<Map<String, dynamic>> getCountriesMetadata() async {
    final uri = Uri.parse('$_baseUrl/countries_metadata.json');
    try {
      final response = await http.get(uri).timeout(_requestTimeout);
      if (response.statusCode != 200) {
        throw Exception('HTTP ${response.statusCode} while loading countries');
      }

      final decoded = jsonDecode(response.body);
      if (decoded is! Map<String, dynamic>) {
        throw const FormatException('Countries metadata is not a JSON object');
      }
      return decoded;
    } catch (e) {
      throw Exception('Could not fetch countries metadata from $uri: $e');
    }
  }

  /// Fetch channels for a specific country.
  Future<List<TvChannel>> getChannelsByCountry(String countryCode) async {
    final code = countryCode.toLowerCase();
    final uri = Uri.parse('$_baseUrl/countries/$code.json');
    try {
      final response = await http.get(uri).timeout(_requestTimeout);
      if (response.statusCode != 200) {
        throw Exception('HTTP ${response.statusCode} while loading $code');
      }

      final decoded = jsonDecode(response.body);
      if (decoded is! List) {
        throw const FormatException('Country channels are not a JSON array');
      }
      return decoded
          .whereType<Map<String, dynamic>>()
          .map(TvChannel.fromJson)
          .toList();
    } catch (e) {
      throw Exception('Could not fetch channels for $code from $uri: $e');
    }
  }
}
