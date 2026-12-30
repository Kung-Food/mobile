import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kung_food/app/root_scope.dart';

void main() {
  testWidgets('a provider that failed is not run again by itself', (
    tester,
  ) async {
    var runs = 0;
    final failing = FutureProvider<int>((ref) async {
      runs++;
      throw Exception('no signal');
    });

    await tester.pumpWidget(
      createRootScope(
        child: Consumer(
          builder: (context, ref, _) {
            ref.watch(failing);
            return const SizedBox();
          },
        ),
      ),
    );
    await tester.pump(const Duration(minutes: 1));

    expect(runs, 1);
  });
}
