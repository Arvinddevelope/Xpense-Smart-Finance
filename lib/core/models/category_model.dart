class Category {
  final String id;
  final String name;
  final String icon;
  final String type; // 'expense' or 'income'
  final String color;

  Category({
    required this.id,
    required this.name,
    required this.icon,
    required this.type,
    required this.color,
  });

  factory Category.fromJson(Map<String, dynamic> json) {
    return Category(
      id: json['id'] ?? '',
      name: json['name'] ?? '',
      icon: json['icon'] ?? '',
      type: json['type'] ?? 'expense',
      color: json['color'] ?? '#FF6B6B',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'icon': icon,
      'type': type,
      'color': color,
    };
  }

  Category copyWith({
    String? id,
    String? name,
    String? icon,
    String? type,
    String? color,
  }) {
    return Category(
      id: id ?? this.id,
      name: name ?? this.name,
      icon: icon ?? this.icon,
      type: type ?? this.type,
      color: color ?? this.color,
    );
  }
}