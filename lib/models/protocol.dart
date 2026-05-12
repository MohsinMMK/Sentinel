final class Protocol {

  Protocol({
    required this.id,
    required this.title,
    required this.category,
    required this.description,
    this.isFavorite = false,
  });
  final String id;
  final String title;
  final String category;
  final String description;
  final bool isFavorite;

  Protocol copyWith({
    String? id,
    String? title,
    String? category,
    String? description,
    bool? isFavorite,
  }) => Protocol(
      id: id ?? this.id,
      title: title ?? this.title,
      category: category ?? this.category,
      description: description ?? this.description,
      isFavorite: isFavorite ?? this.isFavorite,
    );
}
