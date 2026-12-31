import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kung_food/ui/app_look.dart';

void main() {
  test(
    "the licences of the fonts and icons are among the app's licences, once",
    () async {
      TestWidgetsFlutterBinding.ensureInitialized();

      AppLook.prepare();
      AppLook.prepare();

      final licences = await LicenseRegistry.licenses
          .where(
            (licence) => licence.packages.any(
              const {'Inter', 'Bricolage Grotesque', 'Lucide'}.contains,
            ),
          )
          .toList();
      expect(
        [for (final licence in licences) licence.packages.single],
        ['Inter', 'Bricolage Grotesque', 'Lucide'],
      );
      for (final licence in licences) {
        expect(
          licence.paragraphs.map((paragraph) => paragraph.text).join(' '),
          contains(
            licence.packages.single == 'Lucide'
                ? 'ISC License'
                : 'SIL OPEN FONT LICENSE',
          ),
        );
      }
    },
  );
}
