import 'package:cloud_firestore/cloud_firestore.dart';

class NoteModel {
  final String id;
  final String resourceId;
  final String userId;
  final String content;
  final int? page;
  final String? highlightText;
  final DateTime createdAt;

  NoteModel({
    required this.id,
    required this.resourceId,
    required this.userId,
    required this.content,
    this.page,
    this.highlightText,
    required this.createdAt,
  });

  factory NoteModel.fromMap(Map<String, dynamic> map, {String? docId}) {
    return NoteModel(
      id: docId ?? map['id'] ?? '',
      resourceId: map['resourceId'] ?? '',
      userId: map['userId'] ?? '',
      content: map['content'] ?? '',
      page: map['page'],
      highlightText: map['highlightText'],
      createdAt: (map['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'resourceId': resourceId,
      'userId': userId,
      'content': content,
      'page': page,
      'highlightText': highlightText,
      'createdAt': Timestamp.fromDate(createdAt),
    };
  }
}
