import 'package:flutter/material.dart';
import '../models/poster.dart';
import '../models/media_item.dart';
import '../repositories/search_repository.dart';

class SearchProvider with ChangeNotifier {
  final SearchRepository _searchRepository = SearchRepository();

  List<Poster> _searchResults = [];
  List<MediaItem> _localSearchResults = [];
  List<MediaItem> _localCandidates = [];
  bool _isLoading = false;
  String? _errorMessage;
  String _searchQuery = '';
  bool _hasSearched = false;
  int _requestToken = 0;

  List<Poster> get searchResults => _searchResults;
  List<MediaItem> get localSearchResults => _localSearchResults;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  String get searchQuery => _searchQuery;
  bool get hasSearched => _hasSearched;

  String _normalize(String value) {
    return value.trim().toLowerCase()
        .replaceAll('ي', 'ی')
        .replaceAll('ك', 'ک')
        .replaceAll(RegExp(r'\s+'), ' ');
  }

  void updateSearchQuery(String query) {
    if (_searchQuery == query) return;
    _searchQuery = query;
    _hasSearched = false;
    _searchResults = [];
    _localSearchResults = [];
    _errorMessage = null;
    _requestToken++;
    _isLoading = false;
    notifyListeners();
  }

  void triggerSearch({List<MediaItem> localItems = const []}) {
    final query = _searchQuery.trim();
    if (query.isEmpty) {
      clearSearch();
      return;
    }
    if (localItems.isNotEmpty) {
      _localCandidates = List<MediaItem>.of(localItems);
    }
    _hasSearched = true;
    search(query);
  }

  Future<void> search(String query) async {
    final requestToken = ++_requestToken;
    _isLoading = true;
    _errorMessage = null;
    _localSearchResults = [];
    _hasSearched = true;
    notifyListeners();

    try {
      final result = await _searchRepository.search(query);
      if (requestToken != _requestToken) return;
      _searchResults = result.posters;
      _localSearchResults = [];
    } catch (e) {
      if (requestToken != _requestToken) return;
      final normalizedQuery = _normalize(query);
      final seen = <String>{};
      _localSearchResults = _localCandidates.where((item) {
        final key = '\${item.type}:\${item.id}';
        return item.title.trim().isNotEmpty &&
            _normalize(item.title).contains(normalizedQuery) &&
            seen.add(key);
      }).toList();
      _searchResults = [];
      if (_localSearchResults.isEmpty) {
        _errorMessage = e.toString();
      } else {
        // The API is unavailable, but matching titles from the loaded
        // catalogue and local library can still be opened.
        _errorMessage = null;
      }
    } finally {
      if (requestToken == _requestToken) {
        _isLoading = false;
        notifyListeners();
      }
    }
  }

  void clearSearch() {
    _requestToken++;
    _searchQuery = '';
    _searchResults = [];
    _localSearchResults = [];
    _errorMessage = null;
    _hasSearched = false;
    _isLoading = false;
    notifyListeners();
  }
}
