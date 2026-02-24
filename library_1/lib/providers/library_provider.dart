import 'package:flutter/material.dart';
import '../models/resource_model.dart';
import '../models/bookmark_model.dart';
import '../models/note_model.dart';
import '../services/firestore_service.dart';

class LibraryProvider extends ChangeNotifier {
  final FirestoreService _firestoreService = FirestoreService();

  List<BookmarkModel> _bookmarks = [];
  List<NoteModel> _notes = [];
  List<String> _recentlyViewedIds = [];
  List<ResourceModel> _downloadedResources = [];
  bool _isLoading = false;

  List<BookmarkModel> get bookmarks => _bookmarks;
  List<NoteModel> get notes => _notes;
  List<String> get recentlyViewedIds => _recentlyViewedIds;
  List<ResourceModel> get downloadedResources => _downloadedResources;
  bool get isLoading => _isLoading;

  // ─── Initialize for User ───
  void initializeForUser(String userId) {
    _firestoreService.getUserBookmarks(userId).listen((bookmarks) {
      _bookmarks = bookmarks;
      notifyListeners();
    });

    _firestoreService.getUserNotes(userId).listen((notes) {
      _notes = notes;
      notifyListeners();
    });

    _loadRecentlyViewed(userId);
  }

  Future<void> _loadRecentlyViewed(String userId) async {
    try {
      _recentlyViewedIds = await _firestoreService.getRecentlyViewedIds(userId);
      notifyListeners();
    } catch (e) {
      debugPrint('Error loading recently viewed: $e');
    }
  }

  // ─── Bookmarks ───
  bool isBookmarked(String resourceId) {
    return _bookmarks.any((b) => b.resourceId == resourceId);
  }

  Future<void> toggleBookmark(String userId, String resourceId) async {
    final existing = _bookmarks.where((b) => b.resourceId == resourceId).toList();
    if (existing.isNotEmpty) {
      await _firestoreService.removeBookmark(existing.first.id);
    } else {
      final bookmark = BookmarkModel(
        id: '${userId}_$resourceId',
        resourceId: resourceId,
        userId: userId,
        createdAt: DateTime.now(),
      );
      await _firestoreService.addBookmark(bookmark);
    }
  }

  // ─── Notes ───
  Future<void> addNote({
    required String userId,
    required String resourceId,
    required String content,
    int? page,
    String? highlightText,
  }) async {
    final note = NoteModel(
      id: '${userId}_${resourceId}_${DateTime.now().millisecondsSinceEpoch}',
      resourceId: resourceId,
      userId: userId,
      content: content,
      page: page,
      highlightText: highlightText,
      createdAt: DateTime.now(),
    );
    await _firestoreService.addNote(note);
  }

  Future<void> deleteNote(String noteId) async {
    await _firestoreService.deleteNote(noteId);
  }

  List<NoteModel> getNotesForResource(String resourceId) {
    return _notes.where((n) => n.resourceId == resourceId).toList();
  }

  // ─── Recently Viewed ───
  Future<void> addRecentlyViewed(String userId, String resourceId) async {
    await _firestoreService.addRecentlyViewed(userId, resourceId);
    if (!_recentlyViewedIds.contains(resourceId)) {
      _recentlyViewedIds.insert(0, resourceId);
      if (_recentlyViewedIds.length > 20) {
        _recentlyViewedIds = _recentlyViewedIds.sublist(0, 20);
      }
      notifyListeners();
    }
  }

  // ─── Downloads ───
  void addDownload(ResourceModel resource) {
    if (!_downloadedResources.any((r) => r.id == resource.id)) {
      _downloadedResources.add(resource);
      notifyListeners();
    }
  }

  void removeDownload(String resourceId) {
    _downloadedResources.removeWhere((r) => r.id == resourceId);
    notifyListeners();
  }

  // ─── Clear ───
  void clear() {
    _bookmarks = [];
    _notes = [];
    _recentlyViewedIds = [];
    _downloadedResources = [];
    notifyListeners();
  }
}
