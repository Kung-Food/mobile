import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kung_food/ui/app_text_field.dart';

import '../support/pump_app.dart';

void main() {
  late TextEditingController text;

  setUp(() {
    text = TextEditingController();
    addTearDown(() => text.dispose());
  });

  testWidgets('it asks for a keyboard for addresses that changes nothing of '
      'what is typed', (tester) async {
    await pumpInApp(
      tester,
      AppTextField(label: 'Server address', controller: text),
    );

    final field = tester.widget<EditableText>(find.byType(EditableText));
    expect(field.keyboardType, TextInputType.url);
    expect(field.textInputAction, TextInputAction.done);
    expect(field.autocorrect, isFalse);
    expect(field.enableSuggestions, isFalse);
    expect(field.textCapitalization, TextCapitalization.none);
  });

  testWidgets('a screen reader hears its name, and what is wrong with it', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    await pumpInApp(
      tester,
      AppTextField(
        label: 'Server address',
        controller: text,
        error: 'That is not a server address.',
      ),
    );

    expect(find.semantics.byLabel('Server address'), findsOne);
    expect(
      tester.getSemantics(find.text('That is not a server address.')),
      isSemantics(isLiveRegion: true),
    );
    semantics.dispose();
  });

  testWidgets('Done does the work once while it runs', (tester) async {
    var runs = 0;
    await pumpInApp(
      tester,
      AppTextField(
        label: 'Server address',
        controller: text,
        onSubmit: () {
          runs++;
          return Future<void>.delayed(const Duration(seconds: 1));
        },
      ),
    );
    await tester.showKeyboard(find.byType(EditableText));

    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pump(const Duration(seconds: 2));

    expect(runs, 1);
  });
}
