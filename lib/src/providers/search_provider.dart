import 'package:flutter/material.dart';
import '../models/poster.dart';
import '../repositories/search_repository.dart';

class SearchProvider with ChangeNotifier {
  final SearchRepository _searchRepository = SearchRepository();

  List<Poster> _searchResults = [];
  bool _isLoading = false;
  String? _errorMessage;
  String _searchQuery = '';
  bool _hasSearched = false;
  int _requestToken = 0;

  List<Poster> get searchResults => _searchResults;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  String get searchQuery => _searchQuery;
  bool get hasSearched => _hasSearched;

  void updateSearchQuery(String query) {
    if (_searchQuery == query) return;
    _searchQuery = query;
    _hasSearched = false;
    _searchResults = [];
    _errorMessage = null;
    _requestToken++;
    _isLoading = false;
    notifyListeners();
  }

  void triggerSearch() {
    final query = _searchQuery.trim();
    if (query.isEmpty) {
      clearSearch();
      return;
    }
    _hasSearched = true;
    search(query);
  }

  Future<void> search(String query) async {
    final requestToken = ++_requestToken;
    _isLoading = true;
    _errorMessage = null;
    _hasSearched = true;
    notifyListeners();

    try {
      final result = await _searchRepository.search(query);
      if (requestToken != _requestToken) return;
      _searchResults = result.posters;
    } catch (e) {
      if (requestToken != _requestToken) return;
      _errorMessage = e.toString();
      _searchResults = [];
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
    _errorMessage = null;
    _hasSearched = false;
    _isLoading = false;
    notifyListeners();
  }
}
