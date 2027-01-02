import 'package:flutter/widgets.dart';
import 'package:kung_food/ui/app_notice.dart';

/// Says that the phone's recipes could not be read, and offers to try again.
class UnreadRecipesNotice extends StatelessWidget {
  const UnreadRecipesNotice({required this.onTryAgain, super.key});

  final Future<void> Function() onTryAgain;

  @override
  Widget build(BuildContext context) => AppNotice(
    'The recipes on this phone could not be read.',
    actionLabel: 'Try again',
    onAction: onTryAgain,
  );
}
