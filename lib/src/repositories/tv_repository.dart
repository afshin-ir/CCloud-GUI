import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/tv_channel.dart';

class TvRepository {
  // TVGarden's original dataset was archived and its maintained successor is
  // Famelack's public dataset.
  static const String _baseUrl =
      'https://raw.githubusercontent.com/famelack/famelack-data/main/tv';
  static const String _iptvOrgApi = 'https://iptv-org.github.io/api';

  static const Duration _requestTimeout = Duration(seconds: 20);
  static Future<Map<String, String>>? _channelLogoIndex;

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

  /// Enrich channel entries with matching broadcaster logos.
  ///
  /// Logo lookup is deliberately separate from channel loading so a slow or
  /// unavailable logo catalogue never blocks the live channel list.
  Future<List<TvChannel>> addLogosToChannels(List<TvChannel> channels) async {
    try {
      final logoIndex = await (_channelLogoIndex ??= _fetchChannelLogoIndex());
      return channels.map((channel) {
        final key =
            '${channel.country.toLowerCase()}|${_normalizeChannelName(channel.name)}';
        final logoUrl = logoIndex[key];
        return logoUrl == null ? channel : channel.copyWith(logoUrl: logoUrl);
      }).toList();
    } catch (_) {
      // Allow a later country selection to retry if the catalogue is offline.
      _channelLogoIndex = null;
      // Logos are optional decoration; playback must work without them.
      return channels;
    }
  }

  Future<Map<String, String>> _fetchChannelLogoIndex() async {
    final responses = await Future.wait([
      http
          .get(Uri.parse('$_iptvOrgApi/channels.json'))
          .timeout(_requestTimeout),
      http
          .get(Uri.parse('$_iptvOrgApi/logos.json'))
          .timeout(_requestTimeout),
    ]);

    if (responses.any((response) => response.statusCode != 200)) {
      throw Exception('Could not load the IPTV channel logo catalogue');
    }

    final channelsData = jsonDecode(responses[0].body);
    final logosData = jsonDecode(responses[1].body);
    if (channelsData is! List || logosData is! List) {
      throw const FormatException('Invalid IPTV logo catalogue');
    }

    // Choose one current raster logo per IPTV-Org channel. Flutter's standard
    // Image widget can display PNG, JPEG, WebP and GIF without extra packages.
    final bestLogos = <String, Map<String, dynamic>>{};
    for (final item in logosData.whereType<Map<String, dynamic>>()) {
      if (item['in_use'] != true) continue;
      final channelId = item['channel']?.toString();
      final url = item['url']?.toString();
      final format = item['format']?.toString().toUpperCase() ?? '';
      if (channelId == null || url == null || url.isEmpty) continue;
      if (!const {'PNG', 'JPEG', 'JPG', 'WEBP', 'GIF'}.contains(format)) {
        continue;
      }

      final previous = bestLogos[channelId];
      final area = (item['width'] is num ? item['width'] as num : 0) *
          (item['height'] is num ? item['height'] as num : 0);
      final previousArea = previous == null
          ? -1
          : (previous['width'] is num ? previous['width'] as num : 0) *
              (previous['height'] is num ? previous['height'] as num : 0);
      final formatBonus = format == 'PNG' ? 1000000000 : 0;
      final previousFormat = previous?['format']?.toString().toUpperCase();
      final previousBonus = previousFormat == 'PNG' ? 1000000000 : 0;
      if (previous == null || area + formatBonus > previousArea + previousBonus) {
        bestLogos[channelId] = item;
      }
    }

    final logoByChannelId = <String, String>{
      for (final entry in bestLogos.entries)
        entry.key: entry.value['url'].toString(),
    };

    final index = <String, String>{};
    for (final item in channelsData.whereType<Map<String, dynamic>>()) {
      final country = item['country']?.toString().toLowerCase() ?? '';
      final channelId = item['id']?.toString();
      if (country.isEmpty || channelId == null) continue;
      final logoUrl = logoByChannelId[channelId];
      if (logoUrl == null) continue;

      final names = <String>[
        if (item['name'] is String) item['name'] as String,
        if (item['alt_names'] is List)
          ...(item['alt_names'] as List).whereType<String>(),
      ];
      for (final name in names) {
        final normalized = _normalizeChannelName(name);
        if (normalized.isNotEmpty) {
          index.putIfAbsent('$country|$normalized', () => logoUrl);
        }
      }
    }
    return index;
  }

  static String _normalizeChannelName(String name) =>
      name.toLowerCase().replaceAll(RegExp(r'[^a-z0-9]'), '');
}
