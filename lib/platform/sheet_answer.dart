/// What came of the phone's sign-in sheet.
sealed class SheetAnswer {
  const SheetAnswer();
}

/// The page went to the app's own address.
final class SheetRedirected extends SheetAnswer {
  const SheetRedirected(this.address);

  final Uri address;
}

/// The person closed the sheet.
final class SheetCancelled extends SheetAnswer {
  const SheetCancelled();
}

/// A sheet is open already.
final class SheetBusy extends SheetAnswer {
  const SheetBusy();
}

/// No sheet could be shown, or it ended in another way.
final class SheetFailed extends SheetAnswer {
  const SheetFailed();
}
