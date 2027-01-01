import 'package:flutter_test/flutter_test.dart';
import 'package:kung_food/domain/server_fit.dart';

void main() {
  const levels = {
    (1, 1): ServerFit.works,
    (2, 1): ServerFit.works,
    (0, 0): ServerFit.serverTooOld,
    (2, 2): ServerFit.appTooOld,
  };
  for (final MapEntry(key: (api, oldest), value: fit) in levels.entries) {
    test('apiLevel $api and oldestAppLevel $oldest is ${fit.name}', () {
      expect(ServerFit.judgeLevels(apiLevel: api, oldestAppLevel: oldest), fit);
    });
  }
}
