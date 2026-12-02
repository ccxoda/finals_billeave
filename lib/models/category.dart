class Category {
  final String id;
  final String name;
  final String icon;
  final bool isDefault; // user_id is null in the database

  const Category({
    required this.id,
    required this.name,
    required this.icon,
    required this.isDefault,
  });

  factory Category.fromJson(Map<String, dynamic> json) {
    return Category(
      id: json['id'] as String,
      name: json['name'] as String,
      icon: json['icon'] as String,
      isDefault: json['user_id'] == null,
    );
  }
}
