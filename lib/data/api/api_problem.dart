import 'dart:convert';

/// Why a server refused: its status, and the problem document of the answer.
class ApiProblem {
  const ApiProblem({
    required this.status,
    this.type,
    this.title,
    this.detail,
    this.field,
    this.members = const {},
  });

  /// Reads the problem of any body; one that is no JSON object gives only the
  /// status.
  factory ApiProblem.readBody(int status, String body) {
    final Object? document;
    try {
      document = jsonDecode(body);
    } on FormatException {
      return ApiProblem(status: status);
    }
    if (document is! Map<String, Object?>) return ApiProblem(status: status);

    String? readText(Object? value) => value is String ? value : null;

    return ApiProblem(
      status: status,
      type: readText(document['type']),
      title: readText(document['title']),
      detail: readText(document['detail']),
      field: readText(document['field']),
      members: document,
    );
  }

  final int status;

  /// The URN that names the problem, such as
  /// `urn:kungfood:problem:household-suspended`.
  final String? type;
  final String? title;
  final String? detail;

  /// The field of the request that was refused.
  final String? field;

  /// Every member of the document, also those only one problem has.
  final Map<String, Object?> members;
}
