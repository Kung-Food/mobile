import 'package:unorm_dart/unorm_dart.dart' as unorm;

final _controlCharacters = RegExp(r'[\u0000-\u0008\u000e-\u001f\u007f]');
final _spaces = RegExp(r'\s+');
final _marks = RegExp(r'\p{Mn}', unicode: true);

/// Makes what two labels of one tag share, as the server and the web do: no
/// marks and lower case. A search folds more letters than this.
String buildTagKey(String label) {
  final cleaned = label
      .replaceAll(_controlCharacters, '')
      .trim()
      .replaceAll(_spaces, ' ');
  return unorm.nfc(unorm.nfd(cleaned).replaceAll(_marks, '')).toLowerCase();
}
