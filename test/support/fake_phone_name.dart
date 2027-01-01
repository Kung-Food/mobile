import 'package:kung_food/platform/phone_name.dart';

/// A phone of an invented model.
class FakePhoneName implements PhoneName {
  const FakePhoneName();

  @override
  Future<String> read() async => 'Test Phone 1';
}
