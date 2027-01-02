import 'package:flutter_test/flutter_test.dart';
import 'package:kung_food/domain/server_fit.dart';

void main() {
  const levels = {
    (2, 1): ServerFit.works,
    (3, 2): ServerFit.works,
    (1, 1): ServerFit.serverTooOld,
    (3, 3): ServerFit.appTooOld,
  };
  for (final MapEntry(key: (api, oldest), value: fit) in levels.entries) {
    test('apiLevel $api and oldestAppLevel $oldest is ${fit.name}', () {
      expect(ServerFit.judgeLevels(apiLevel: api, oldestAppLevel: oldest), fit);
    });
  }
}
