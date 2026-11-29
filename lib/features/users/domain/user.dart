final class User {
  const new({required this.id, required this.login, required this.avatarUrl});

  final int id;
  final String login;
  final String avatarUrl;

  @override
  // Domain stays free of package imports, so this cannot use @immutable.
  // ignore: avoid_equals_and_hash_code_on_mutable_classes
  bool operator ==(Object other) {
    return other is User &&
        other.id == id &&
        other.login == login &&
        other.avatarUrl == avatarUrl;
  }

  @override
  // Domain stays free of package imports, so this cannot use @immutable.
  // ignore: avoid_equals_and_hash_code_on_mutable_classes
  int get hashCode => Object.hash(id, login, avatarUrl);
}
