class CategoryModel {
  final String id;
  final String name;
  final String icon;
  final int resourceCount;

  CategoryModel({
    required this.id,
    required this.name,
    this.icon = '📁',
    this.resourceCount = 0,
  });

  factory CategoryModel.fromMap(Map<String, dynamic> map, {String? docId}) {
    return CategoryModel(
      id: docId ?? map['id'] ?? '',
      name: map['name'] ?? '',
      icon: map['icon'] ?? '📁',
      resourceCount: map['resourceCount'] ?? 0,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'icon': icon,
      'resourceCount': resourceCount,
    };
  }
}
