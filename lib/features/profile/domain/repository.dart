final class Repository {
  const new({
    required this.id,
    required this.name,
    required this.description,
    required this.language,
    required this.stars,
    required this.updatedAt,
    required this.isFork,
    required this.htmlUrl,
  });

  final int id;
  final String name;
  final String? description;
  final String? language;
  final int stars;
  final DateTime updatedAt;
  final bool isFork;
  final String htmlUrl;
}
