import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

/// Retrieves plot text exclusively from English Wikipedia and translates it
/// to Persian. Results are cached locally to avoid repeated network requests.
class EnglishWikipediaPlotService {
  static final http.Client _client = http.Client();
  static const _timeout = Duration(seconds: 12);

  static Future<Map<String, String>?> getPersianPlot({
    required String title,
    required int year,
  }) async {
    final cleanTitle = title.trim();
    if (cleanTitle.isEmpty) return null;

    final prefs = await SharedPreferences.getInstance();
    final cacheKey = 'en_wikipedia_plot_fa_${cleanTitle.toLowerCase()}_$year';
    final cached = prefs.getString(cacheKey);
    if (cached != null) {
      if (cached.isEmpty) return null;
      final decoded = jsonDecode(cached) as Map<String, dynamic>;
      return decoded.map((key, value) => MapEntry(key, value.toString()));
    }

    try {
      final query = year > 0
          ? '$cleanTitle $year film'
          : '$cleanTitle film';
      final searchUri = Uri.https('en.wikipedia.org', '/w/api.php', {
        'action': 'query',
        'list': 'search',
        'srsearch': query,
        'srnamespace': '0',
        'srlimit': '5',
        'format': 'json',
        'origin': '*',
      });
      final searchResponse = await _client.get(searchUri).timeout(_timeout);
      if (searchResponse.statusCode != 200) return null;
      final searchJson = jsonDecode(searchResponse.body) as Map<String, dynamic>;
      final results = (searchJson['query']?['search'] as List?) ?? [];
      if (results.isEmpty) return null;

      // Prefer a title that resembles the requested title and, where possible,
      // contains the requested release year. Never use non-English Wikipedia.
      final requested = _normalise(cleanTitle);
      // Do not guess when the app only supplies a Persian/localized title.
      // An unrelated Wikipedia article is worse than showing no plot.
      if (requested.length < 3) return null;
      Map<String, dynamic>? selected;
      for (final item in results) {
        final row = item as Map<String, dynamic>;
        final candidate = _normalise((row['title'] ?? '').toString());
        if (candidate == requested ||
            candidate.startsWith('$requested ') ||
            (candidate.contains(requested) && requested.length > 4)) {
          selected = row;
          break;
        }
      }
      if (selected == null) return null;
      final pageTitle = selected['title']?.toString();
      if (pageTitle == null || pageTitle.isEmpty) return null;

      final sectionsUri = Uri.https('en.wikipedia.org', '/w/api.php', {
        'action': 'parse',
        'page': pageTitle,
        'prop': 'sections',
        'format': 'json',
        'origin': '*',
      });
      final sectionsResponse = await _client.get(sectionsUri).timeout(_timeout);
      if (sectionsResponse.statusCode != 200) return null;
      final sectionsJson = jsonDecode(sectionsResponse.body) as Map<String, dynamic>;
      final sections = (sectionsJson['parse']?['sections'] as List?) ?? [];
      final plotSection = sections.cast<Map>().where((section) {
        final line = (section['line'] ?? '').toString().toLowerCase();
        return line == 'plot' || line == 'synopsis' || line == 'plot summary';
      }).toList();

      String sourceText = '';
      if (plotSection.isNotEmpty) {
        final index = plotSection.first['index']?.toString();
        final plotUri = Uri.https('en.wikipedia.org', '/w/api.php', {
          'action': 'parse',
          'page': pageTitle,
          'prop': 'wikitext',
          'section': index ?? '0',
          'format': 'json',
          'origin': '*',
        });
        final plotResponse = await _client.get(plotUri).timeout(_timeout);
        if (plotResponse.statusCode == 200) {
          final plotJson = jsonDecode(plotResponse.body) as Map<String, dynamic>;
          sourceText = (plotJson['parse']?['wikitext']?['*'] ?? '').toString();
        }
      }

      if (sourceText.isEmpty) {
        final extractUri = Uri.https('en.wikipedia.org', '/w/api.php', {
          'action': 'query',
          'prop': 'extracts',
          'exintro': '1',
          'explaintext': '1',
          'titles': pageTitle,
          'format': 'json',
          'origin': '*',
        });
        final extractResponse = await _client.get(extractUri).timeout(_timeout);
        if (extractResponse.statusCode == 200) {
          final extractJson = jsonDecode(extractResponse.body) as Map<String, dynamic>;
          final pages = extractJson['query']?['pages'] as Map<String, dynamic>?;
          if (pages != null && pages.isNotEmpty) {
            sourceText = (pages.values.first['extract'] ?? '').toString();
          }
        }
      } else {
        sourceText = _cleanWikitext(sourceText);
      }

      sourceText = sourceText.trim();
      if (sourceText.length < 100) return null;
      final translated = await _translateToPersian(sourceText);
      if (translated == null || translated.trim().isEmpty) return null;
      final pageUrl = 'https://en.wikipedia.org/wiki/${Uri.encodeComponent(pageTitle.replaceAll(' ', '_'))}';
      final result = <String, String>{'text': translated, 'sourceTitle': pageTitle, 'sourceUrl': pageUrl};
      await prefs.setString(cacheKey, jsonEncode(result));
      return result;
    } catch (_) {
      return null;
    }
  }

  static String _normalise(String value) => value
      .toLowerCase()
      .replaceAll(RegExp(r'[^a-z0-9 ]'), '')
      .replaceAll(RegExp(r'\s+'), ' ')
      .trim();

  static String _cleanWikitext(String value) {
    return value
        .replaceAll(RegExp(r'<ref[^>]*>.*?</ref>', dotAll: true), '')
        .replaceAll(RegExp(r'<ref[^>]*/>'), '')
        .replaceAll(RegExp(r'\{\{[^{}]*\}\}'), '')
        .replaceAll(RegExp(r'\[\[(?:[^\]|]*\|)?([^\]]+)\]\]'), r'\1')
        .replaceAll(RegExp(r"'''?"), '')
        .replaceAll(RegExp(r'\n{3,}'), '\n\n')
        .trim();
  }

  static Future<String?> _translateToPersian(String text) async {
    // Google's public web translation endpoint does not require an API key.
    // Split long plot sections to stay within practical request limits.
    final chunks = <String>[];
    var remaining = text;
    while (remaining.isNotEmpty) {
      if (remaining.length <= 2800) {
        chunks.add(remaining);
        break;
      }
      var cut = remaining.lastIndexOf('. ', 2800);
      if (cut < 1200) cut = remaining.lastIndexOf(' ', 2800);
      if (cut < 1) cut = 2800;
      chunks.add(remaining.substring(0, cut + 1));
      remaining = remaining.substring(cut + 1).trimLeft();
    }

    final translated = <String>[];
    for (final chunk in chunks) {
      final uri = Uri.https('translate.googleapis.com', '/translate_a/single', {
        'client': 'gtx',
        'sl': 'en',
        'tl': 'fa',
        'dt': 't',
        'q': chunk,
      });
      final response = await _client.get(uri).timeout(_timeout);
      if (response.statusCode != 200) return null;
      final data = jsonDecode(response.body) as List;
      final segments = data.isNotEmpty && data[0] is List ? data[0] as List : [];
      final buffer = StringBuffer();
      for (final segment in segments) {
        if (segment is List && segment.isNotEmpty && segment[0] is String) {
          buffer.write(segment[0]);
        }
      }
      final value = buffer.toString().trim();
      if (value.isEmpty) return null;
      translated.add(value);
    }
    return translated.join('\n\n');
  }
}
