import 'package:cloud_firestore/cloud_firestore.dart';

enum ContentType { ebook, journal, video, article }

class ResourceModel {
  final String id;
  final String title;
  final String author;
  final String publisher;
  final String description;
  final ContentType contentType;
  final String category;
  final String? coverUrl;
  final String? fileUrl;
  final int publicationYear;
  final DateTime createdAt;
  final int viewCount;
  final int downloadCount;
  final String? subject;
  final List<String> tags;
  
  // New fields for enhanced details
  final String? isbn;
  final String? language;
  final int? pageCount;
  final String? format;
  final String? edition;
  final String? fileSize;
  final String? accessType;

  // Journal specific fields
  final String? issn;
  final String? volume;
  final String? issue;
  final String? doi;

  ResourceModel({
    required this.id,
    required this.title,
    required this.author,
    this.publisher = '',
    this.description = '',
    required this.contentType,
    required this.category,
    this.coverUrl,
    this.fileUrl,
    this.publicationYear = 2024,
    required this.createdAt,
    this.viewCount = 0,
    this.downloadCount = 0,
    this.subject,
    this.tags = const [],
    this.isbn,
    this.language,
    this.pageCount,
    this.format,
    this.edition,
    this.fileSize,
    this.accessType,
    this.issn,
    this.volume,
    this.issue,
    this.doi,
  });

  String get contentTypeLabel {
    switch (contentType) {
      case ContentType.ebook:
        return 'eBook';
      case ContentType.journal:
        return 'Journal';
      case ContentType.video:
        return 'Video';
      case ContentType.article:
        return 'Article';
    }
  }

  String get contentTypeIcon {
    switch (contentType) {
      case ContentType.ebook:
        return '📚';
      case ContentType.journal:
        return '📰';
      case ContentType.video:
        return '🎬';
      case ContentType.article:
        return '📄';
    }
  }

  factory ResourceModel.fromMap(Map<String, dynamic> map, {String? docId}) {
    return ResourceModel(
      id: docId ?? map['id'] ?? '',
      title: map['title'] ?? '',
      author: map['author'] ?? '',
      publisher: map['publisher'] ?? '',
      description: map['description'] ?? '',
      contentType: _parseContentType(map['contentType']),
      category: map['category'] ?? 'General',
      coverUrl: map['coverUrl'],
      fileUrl: map['fileUrl'],
      publicationYear: map['publicationYear'] ?? 2024,
      createdAt: (map['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
      viewCount: map['viewCount'] ?? 0,
      downloadCount: map['downloadCount'] ?? 0,
      subject: map['subject'],
      tags: List<String>.from(map['tags'] ?? []),
      isbn: map['isbn'],
      language: map['language'],
      pageCount: map['pageCount'],
      format: map['format'],
      edition: map['edition'],
      fileSize: map['fileSize'],
      accessType: map['accessType'],
      issn: map['issn'],
      volume: map['volume'],
      issue: map['issue'],
      doi: map['doi'],
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'author': author,
      'publisher': publisher,
      'description': description,
      'contentType': contentType.name,
      'category': category,
      'coverUrl': coverUrl,
      'fileUrl': fileUrl,
      'publicationYear': publicationYear,
      'createdAt': Timestamp.fromDate(createdAt),
      'viewCount': viewCount,
      'downloadCount': downloadCount,
      'subject': subject,
      'tags': tags,
      'isbn': isbn,
      'language': language,
      'pageCount': pageCount,
      'format': format,
      'edition': edition,
      'fileSize': fileSize,
      'accessType': accessType,
      'issn': issn,
      'volume': volume,
      'issue': issue,
      'doi': doi,
    };
  }

  static ContentType _parseContentType(dynamic value) {
    if (value == null) return ContentType.ebook;
    final str = value.toString().toLowerCase();
    switch (str) {
      case 'journal':
        return ContentType.journal;
      case 'video':
        return ContentType.video;
      case 'article':
        return ContentType.article;
      default:
        return ContentType.ebook;
    }
  }
}
