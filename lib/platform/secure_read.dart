/// What came of reading from the secure store.
sealed class SecureRead {
  const SecureRead();
}

/// The text kept under the key, or null when nothing is.
final class SecureValue extends SecureRead {
  const SecureValue(this.text);

  final String? text;
}

/// Something is kept, and the key that could read it is gone.
final class SecureKeyLost extends SecureRead {
  const SecureKeyLost();
}
