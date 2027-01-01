/// A household of an account, as the server last said.
class Household {
  const Household({
    required this.id,
    required this.name,
    this.isSuspended = false,
  });

  final String id;
  final String name;

  /// One that an admin has suspended cannot be opened.
  final bool isSuspended;
}
