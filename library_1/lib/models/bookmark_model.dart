import 'package:cloud_firestore/cloud_firestore.dart';

class BookmarkModel {
  final String id;
  final String resourceId;
  final String userId;
  final DateTime createdAt;

  BookmarkModel({
    required this.id,
    required this.resourceId,
    required this.userId,
    required this.createdAt,
  });

  factory BookmarkModel.fromMap(Map<String, dynamic> map, {String? docId}) {
    return BookmarkModel(
      id: docId ?? map['id'] ?? '',
      resourceId: map['resourceId'] ?? '',
      userId: map['userId'] ?? '',
      createdAt: (map['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'resourceId': resourceId,
      'userId': userId,
      'createdAt': Timestamp.fromDate(createdAt),
    };
  }
}
