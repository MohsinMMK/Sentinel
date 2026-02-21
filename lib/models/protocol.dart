class Protocol {
  final String id;
  final String title;
  final String category;
  final String description;
  final bool isFavorite;

  Protocol({
    required this.id,
    required this.title,
    required this.category,
    required this.description,
    this.isFavorite = false,
  });

  Protocol copyWith({
    String? id,
    String? title,
    String? category,
    String? description,
    bool? isFavorite,
  }) {
    return Protocol(
      id: id ?? this.id,
      title: title ?? this.title,
      category: category ?? this.category,
      description: description ?? this.description,
      isFavorite: isFavorite ?? this.isFavorite,
    );
  }
}
