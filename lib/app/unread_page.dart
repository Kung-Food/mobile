import 'package:flutter/widgets.dart';
import 'package:kung_food/ui/app_button.dart';
import 'package:kung_food/ui/app_page.dart';
import 'package:kung_food/ui/app_text.dart';

/// Says that the list of kitchens could not be read, and offers to try again.
class UnreadPage extends StatelessWidget {
  const UnreadPage({required this.onTryAgain, super.key});

  final Future<void> Function() onTryAgain;

  @override
  Widget build(BuildContext context) => AppPage(
    title: 'Kung Food',
    children: [
      Text(
        'Your kitchens could not be read.',
        style: AppText.read(context).body,
      ),
      const SizedBox(height: 16),
      AppButton(label: 'Try again', fullWidth: true, onTap: onTryAgain),
    ],
  );
}
