import 'package:flutter/material.dart';
import '../models/resource_model.dart';
import '../services/firestore_service.dart';

class ResourceProvider extends ChangeNotifier {
  final FirestoreService _firestoreService = FirestoreService();

  List<ResourceModel> _allResources = [];
  List<ResourceModel> _searchResults = [];
  List<ResourceModel> _trendingResources = [];
  List<ResourceModel> _recentResources = [];
  bool _isLoading = false;
  String _searchQuery = '';
  String _selectedCategory = 'All';
  ContentType? _selectedContentType;
  String _sortBy = 'relevance'; // relevance, newest, popular
  bool _isGridView = true;

  List<ResourceModel> get allResources => _allResources;
  List<ResourceModel> get searchResults => _searchResults;
  List<ResourceModel> get trendingResources => _trendingResources;
  List<ResourceModel> get recentResources => _recentResources;
  bool get isLoading => _isLoading;
  String get searchQuery => _searchQuery;
  String get selectedCategory => _selectedCategory;
  ContentType? get selectedContentType => _selectedContentType;
  String get sortBy => _sortBy;
  bool get isGridView => _isGridView;

  // ─── Load All Resources ───
  Future<void> loadResources() async {
    _isLoading = true;
    notifyListeners();

    try {
      _firestoreService.getResources().listen((resources) {
        _allResources = resources;
        _isLoading = false;
        notifyListeners();
      });
    } catch (e) {
      _isLoading = false;
      notifyListeners();
    }
  }

  // ─── Load Trending ───
  Future<void> loadTrending() async {
    try {
      _trendingResources = await _firestoreService.getTrendingResources();
      notifyListeners();
    } catch (e) {
      debugPrint('Error loading trending: $e');
    }
  }

  // ─── Load Recent ───
  Future<void> loadRecent() async {
    try {
      _recentResources = await _firestoreService.getRecentResources();
      notifyListeners();
    } catch (e) {
      debugPrint('Error loading recent: $e');
    }
  }

  // ─── Search ───
  Future<void> search(String query) async {
    _searchQuery = query;
    if (query.isEmpty) {
      _searchResults = [];
      notifyListeners();
      return;
    }

    _isLoading = true;
    notifyListeners();

    try {
      _searchResults = await _firestoreService.searchResources(query);
      _applyFiltersAndSort();
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _isLoading = false;
      notifyListeners();
    }
  }

  // ─── Filters ───
  void setCategory(String category) {
    _selectedCategory = category;
    _applyFiltersAndSort();
    notifyListeners();
  }

  void setContentType(ContentType? type) {
    _selectedContentType = type;
    _applyFiltersAndSort();
    notifyListeners();
  }

  void setSortBy(String sort) {
    _sortBy = sort;
    _applyFiltersAndSort();
    notifyListeners();
  }

  void toggleViewMode() {
    _isGridView = !_isGridView;
    notifyListeners();
  }

  void _applyFiltersAndSort() {
    List<ResourceModel> filtered = List.from(
      _searchQuery.isNotEmpty ? _searchResults : _allResources,
    );

    // Category filter
    if (_selectedCategory != 'All') {
      filtered = filtered.where((r) => r.category == _selectedCategory).toList();
    }

    // Content type filter
    if (_selectedContentType != null) {
      filtered = filtered.where((r) => r.contentType == _selectedContentType).toList();
    }

    // Sort
    switch (_sortBy) {
      case 'newest':
        filtered.sort((a, b) => b.createdAt.compareTo(a.createdAt));
        break;
      case 'popular':
        filtered.sort((a, b) => b.viewCount.compareTo(a.viewCount));
        break;
      default: // relevance - by title match
        break;
    }

    _searchResults = filtered;
  }

  void clearFilters() {
    _selectedCategory = 'All';
    _selectedContentType = null;
    _sortBy = 'relevance';
    notifyListeners();
  }

  // ─── Get Resource By ID ───
  ResourceModel? getResourceById(String id) {
    try {
      return _allResources.firstWhere((r) => r.id == id);
    } catch (_) {
      return null;
    }
  }

  // ─── Get filtered list by category for display ───
  List<ResourceModel> getFilteredResources() {
    if (_selectedCategory == 'All') return _allResources;
    return _allResources.where((r) => r.category == _selectedCategory).toList();
  }

  // ─── Categories from data ───
  List<String> get categories {
    final cats = _allResources.map((r) => r.category).toSet().toList();
    cats.sort();
    return ['All', ...cats];
  }
}
