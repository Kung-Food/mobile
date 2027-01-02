/// Opens an address outside the app.
abstract interface class LinkOpener {
  /// Says whether the phone could open it.
  Future<bool> openLink(Uri address);
}
