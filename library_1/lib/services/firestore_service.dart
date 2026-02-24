import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/resource_model.dart';
import '../models/bookmark_model.dart';
import '../models/note_model.dart';
import '../models/notification_model.dart';
import '../models/user_model.dart';

class FirestoreService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  // ═══════════ RESOURCES ═══════════

  Stream<List<ResourceModel>> getResources() {
    return _db
        .collection('resources')
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snap) => snap.docs
            .map((doc) => ResourceModel.fromMap(doc.data(), docId: doc.id))
            .toList());
  }

  Future<List<ResourceModel>> getResourcesByCategory(String category) async {
    final snap = await _db
        .collection('resources')
        .where('category', isEqualTo: category)
        .get();
    return snap.docs
        .map((doc) => ResourceModel.fromMap(doc.data(), docId: doc.id))
        .toList();
  }

  Future<List<ResourceModel>> getTrendingResources() async {
    final snap = await _db
        .collection('resources')
        .orderBy('viewCount', descending: true)
        .limit(10)
        .get();
    return snap.docs
        .map((doc) => ResourceModel.fromMap(doc.data(), docId: doc.id))
        .toList();
  }

  Future<List<ResourceModel>> getRecentResources() async {
    final snap = await _db
        .collection('resources')
        .orderBy('createdAt', descending: true)
        .limit(10)
        .get();
    return snap.docs
        .map((doc) => ResourceModel.fromMap(doc.data(), docId: doc.id))
        .toList();
  }

  Future<List<ResourceModel>> searchResources(String query) async {
    final queryLower = query.toLowerCase();
    final snap = await _db.collection('resources').get();
    return snap.docs
        .map((doc) => ResourceModel.fromMap(doc.data(), docId: doc.id))
        .where((r) =>
            r.title.toLowerCase().contains(queryLower) ||
            r.author.toLowerCase().contains(queryLower) ||
            r.description.toLowerCase().contains(queryLower) ||
            r.category.toLowerCase().contains(queryLower))
        .toList();
  }

  Future<void> addResource(ResourceModel resource) async {
    await _db.collection('resources').doc(resource.id).set(resource.toMap());
  }

  Future<void> updateResource(ResourceModel resource) async {
    await _db.collection('resources').doc(resource.id).update(resource.toMap());
  }

  Future<void> deleteResource(String id) async {
    await _db.collection('resources').doc(id).delete();
  }

  Future<void> incrementViewCount(String resourceId) async {
    await _db.collection('resources').doc(resourceId).update({
      'viewCount': FieldValue.increment(1),
    });
  }

  Future<void> incrementDownloadCount(String resourceId) async {
    await _db.collection('resources').doc(resourceId).update({
      'downloadCount': FieldValue.increment(1),
    });
  }

  // ═══════════ BOOKMARKS ═══════════

  Stream<List<BookmarkModel>> getUserBookmarks(String userId) {
    return _db
        .collection('bookmarks')
        .where('userId', isEqualTo: userId)
        .snapshots()
        .map((snap) {
      final list = snap.docs
          .map((doc) => BookmarkModel.fromMap(doc.data(), docId: doc.id))
          .toList();
      list.sort((a, b) => b.createdAt.compareTo(a.createdAt));
      return list;
    });
  }

  Future<void> addBookmark(BookmarkModel bookmark) async {
    await _db.collection('bookmarks').doc(bookmark.id).set(bookmark.toMap());
  }

  Future<void> removeBookmark(String bookmarkId) async {
    await _db.collection('bookmarks').doc(bookmarkId).delete();
  }

  Future<bool> isBookmarked(String userId, String resourceId) async {
    final snap = await _db
        .collection('bookmarks')
        .where('userId', isEqualTo: userId)
        .where('resourceId', isEqualTo: resourceId)
        .get();
    return snap.docs.isNotEmpty;
  }

  // ═══════════ NOTES ═══════════

  Stream<List<NoteModel>> getUserNotes(String userId) {
    return _db
        .collection('notes')
        .where('userId', isEqualTo: userId)
        .snapshots()
        .map((snap) {
      final list = snap.docs
          .map((doc) => NoteModel.fromMap(doc.data(), docId: doc.id))
          .toList();
      list.sort((a, b) => b.createdAt.compareTo(a.createdAt));
      return list;
    });
  }

  Future<List<NoteModel>> getResourceNotes(String userId, String resourceId) async {
    final snap = await _db
        .collection('notes')
        .where('userId', isEqualTo: userId)
        .where('resourceId', isEqualTo: resourceId)
        .get();
    return snap.docs
        .map((doc) => NoteModel.fromMap(doc.data(), docId: doc.id))
        .toList();
  }

  Future<void> addNote(NoteModel note) async {
    await _db.collection('notes').doc(note.id).set(note.toMap());
  }

  Future<void> deleteNote(String noteId) async {
    await _db.collection('notes').doc(noteId).delete();
  }

  // ═══════════ NOTIFICATIONS ═══════════

  Stream<List<NotificationModel>> getUserNotifications(String userId) {
    return _db
        .collection('notifications')
        .where('userId', isEqualTo: userId)
        .snapshots()
        .map((snap) {
      final list = snap.docs
          .map((doc) => NotificationModel.fromMap(doc.data(), docId: doc.id))
          .toList();
      list.sort((a, b) => b.createdAt.compareTo(a.createdAt));
      return list;
    });
  }

  Future<void> addNotification(NotificationModel notification) async {
    await _db
        .collection('notifications')
        .doc(notification.id)
        .set(notification.toMap());
  }

  Future<void> markNotificationRead(String notificationId) async {
    await _db
        .collection('notifications')
        .doc(notificationId)
        .update({'isRead': true});
  }

  Future<void> markAllNotificationsRead(String userId) async {
    final batch = _db.batch();
    final snap = await _db
        .collection('notifications')
        .where('userId', isEqualTo: userId)
        .where('isRead', isEqualTo: false)
        .get();
    for (var doc in snap.docs) {
      batch.update(doc.reference, {'isRead': true});
    }
    await batch.commit();
  }

  // ═══════════ RECENTLY VIEWED ═══════════

  Future<void> addRecentlyViewed(String userId, String resourceId) async {
    await _db
        .collection('users')
        .doc(userId)
        .collection('recentlyViewed')
        .doc(resourceId)
        .set({
      'resourceId': resourceId,
      'viewedAt': Timestamp.now(),
    });
  }

  Future<List<Map<String, dynamic>>> getRecentlyViewed(String userId) async {
    final snap = await _db
        .collection('users')
        .doc(userId)
        .collection('recentlyViewed')
        .orderBy('viewedAt', descending: true)
        .limit(20)
        .get();
    
    return snap.docs.map((doc) => {
      'resourceId': doc['resourceId'],
      'viewedAt': (doc['viewedAt'] as Timestamp).toDate(),
    }).toList();
  }

  Future<List<String>> getRecentlyViewedIds(String userId) async {
    final snap = await _db
        .collection('users')
        .doc(userId)
        .collection('recentlyViewed')
        .orderBy('viewedAt', descending: true)
        .limit(20)
        .get();
    return snap.docs.map((doc) => doc.id).toList();
  }

  // ═══════════ USER MANAGEMENT (ADMIN) ═══════════

  Stream<List<UserModel>> getAllUsers() {
    return _db.collection('users').orderBy('createdAt', descending: true).snapshots().map((snap) {
      return snap.docs.map((doc) => UserModel.fromMap(doc.data())).toList();
    });
  }

  Future<List<ResourceModel>> getResourcesByIds(List<String> ids) async {
    if (ids.isEmpty) return [];
    // Firestore 'where in' is limited to 10 items. We'll fetch in chunks or just fetch all logic if needed.
    // For simplicity, if list is small, we can use 'whereIn'.
    // However, 'whereIn' fetches documents where field is in array.
    // Here we have document IDs. We can't use whereIn on documentID easily in all SDKs, 
    // but FieldPath.documentId works.
    
    if (ids.length > 10) {
      // Simple fallback: fetch individually (not efficient but safe for < 20 items)
      List<ResourceModel> resources = [];
      for (var id in ids) {
        final doc = await _db.collection('resources').doc(id).get();
        if (doc.exists && doc.data() != null) {
          resources.add(ResourceModel.fromMap(doc.data()!, docId: doc.id));
        }
      }
      return resources;
    }

    final snap = await _db
        .collection('resources')
        .where(FieldPath.documentId, whereIn: ids)
        .get();
    
    return snap.docs
        .map((doc) => ResourceModel.fromMap(doc.data(), docId: doc.id))
        .toList();
  }

  // ═══════════ SEED DATA ═══════════

  Future<void> seedResources() async {
    final snap = await _db.collection('resources').limit(1).get();
    if (snap.docs.isNotEmpty) return;

    final sampleResources = [
      ResourceModel(
        id: 'res_001',
        title: 'Introduction to Algorithms',
        author: 'Thomas H. Cormen',
        publisher: 'MIT Press',
        description: 'A comprehensive textbook on algorithms covering a broad range of topics in depth, yet makes their design and analysis accessible to all levels of readers.',
        contentType: ContentType.ebook,
        category: 'Computer Science',
        publicationYear: 2022,
        createdAt: DateTime.now(),
        viewCount: 1250,
        downloadCount: 890,
        subject: 'Algorithms',
        tags: ['algorithms', 'data-structures', 'computer-science'],
      ),
      ResourceModel(
        id: 'res_002',
        title: 'Machine Learning: A Probabilistic Perspective',
        author: 'Kevin P. Murphy',
        publisher: 'MIT Press',
        description: 'A comprehensive introduction to machine learning that uses probabilistic models and inference as a unifying approach.',
        contentType: ContentType.ebook,
        category: 'Artificial Intelligence',
        publicationYear: 2023,
        createdAt: DateTime.now().subtract(const Duration(days: 2)),
        viewCount: 980,
        downloadCount: 650,
        subject: 'Machine Learning',
        tags: ['machine-learning', 'AI', 'statistics'],
      ),
      ResourceModel(
        id: 'res_003',
        title: 'Advances in Neural Information Processing',
        author: 'Various Authors',
        publisher: 'NeurIPS Foundation',
        description: 'The latest research papers from the NeurIPS conference covering cutting-edge advances in neural networks and deep learning.',
        contentType: ContentType.journal,
        category: 'Artificial Intelligence',
        publicationYear: 2024,
        createdAt: DateTime.now().subtract(const Duration(days: 1)),
        viewCount: 760,
        downloadCount: 420,
        subject: 'Deep Learning',
        tags: ['neural-networks', 'deep-learning', 'research'],
      ),
      ResourceModel(
        id: 'res_004',
        title: 'Flutter Development Masterclass',
        author: 'Dr. Angela Yu',
        publisher: 'Academic Media',
        description: 'A comprehensive video course covering Flutter app development from beginner to advanced concepts, including state management and Firebase integration.',
        contentType: ContentType.video,
        category: 'Mobile Development',
        publicationYear: 2024,
        createdAt: DateTime.now().subtract(const Duration(days: 3)),
        viewCount: 2100,
        downloadCount: 0,
        subject: 'Flutter',
        tags: ['flutter', 'dart', 'mobile-development'],
      ),
      ResourceModel(
        id: 'res_005',
        title: 'The Impact of Quantum Computing on Cryptography',
        author: 'Dr. Sarah Chen',
        publisher: 'IEEE',
        description: 'An in-depth article examining how quantum computing advancements may affect current cryptographic systems and the transition to post-quantum cryptography.',
        contentType: ContentType.article,
        category: 'Computer Science',
        publicationYear: 2024,
        createdAt: DateTime.now().subtract(const Duration(days: 5)),
        viewCount: 540,
        downloadCount: 310,
        subject: 'Quantum Computing',
        tags: ['quantum', 'cryptography', 'security'],
      ),
      ResourceModel(
        id: 'res_006',
        title: 'Data Science with Python',
        author: 'Jake VanderPlas',
        publisher: 'O\'Reilly Media',
        description: 'Learn essential tools for working with data in Python, including IPython, NumPy, Pandas, Matplotlib, Scikit-Learn, and other related tools.',
        contentType: ContentType.ebook,
        category: 'Data Science',
        publicationYear: 2023,
        createdAt: DateTime.now().subtract(const Duration(days: 7)),
        viewCount: 1560,
        downloadCount: 1100,
        subject: 'Data Science',
        tags: ['python', 'data-science', 'machine-learning'],
      ),
      ResourceModel(
        id: 'res_007',
        title: 'Nature Reviews: Physics',
        author: 'Editorial Board',
        publisher: 'Springer Nature',
        description: 'High-quality review articles covering the full breadth of physics, from fundamental research to applied physics and engineering.',
        contentType: ContentType.journal,
        category: 'Physics',
        publicationYear: 2024,
        createdAt: DateTime.now().subtract(const Duration(days: 4)),
        viewCount: 430,
        downloadCount: 280,
        subject: 'Physics',
        tags: ['physics', 'research', 'review'],
      ),
      ResourceModel(
        id: 'res_008',
        title: 'Blockchain and Distributed Ledger Technology',
        author: 'Prof. Andreas Antonopoulos',
        publisher: 'Cambridge University Press',
        description: 'A deep dive into the technical foundations and applications of blockchain technology in modern computing architectures.',
        contentType: ContentType.ebook,
        category: 'Computer Science',
        publicationYear: 2023,
        createdAt: DateTime.now().subtract(const Duration(days: 10)),
        viewCount: 670,
        downloadCount: 490,
        subject: 'Blockchain',
        tags: ['blockchain', 'distributed-systems', 'cryptography'],
      ),
    ];

    for (final resource in sampleResources) {
      await _db.collection('resources').doc(resource.id).set(resource.toMap());
    }
  }
}
