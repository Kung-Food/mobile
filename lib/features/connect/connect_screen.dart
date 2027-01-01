import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:kung_food/domain/connect_outcome.dart';
import 'package:kung_food/features/shared/server_words.dart';
import 'package:kung_food/features/shared/signing_in.dart';
import 'package:kung_food/ui/app_button.dart';
import 'package:kung_food/ui/app_page.dart';
import 'package:kung_food/ui/app_text.dart';
import 'package:kung_food/ui/app_text_field.dart';

/// Takes a server's address and signs in to it.
class ConnectScreen extends ConsumerStatefulWidget {
  const ConnectScreen({required this.title, this.onSignedIn, super.key});

  final String title;

  /// Leaves the screen, when it was opened over another.
  final VoidCallback? onSignedIn;

  @override
  ConsumerState<ConnectScreen> createState() => _ConnectScreenState();
}

class _ConnectScreenState extends ConsumerState<ConnectScreen> {
  final TextEditingController _address = TextEditingController();
  String? _error;

  @override
  void dispose() {
    _address.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AppPage(
    title: widget.title,
    children: [
      Text(
        'Sign in to your Kung Food server.',
        style: AppText.read(context).body,
      ),
      const SizedBox(height: 16),
      AppTextField(
        label: 'Server address',
        example: 'kitchen.example.com',
        controller: _address,
        error: _error,
        onSubmit: _connect,
        onChanged: (_) => _showError(null),
      ),
      const SizedBox(height: 16),
      AppButton(label: 'Continue', fullWidth: true, onTap: _connect),
    ],
  );

  /// Signs in to what was typed, and says why when it could not.
  Future<void> _connect() async {
    final signingIn = ref.read(signingInProvider.notifier);
    _showError(null);
    final outcome = await signingIn.connect(
      _address.text,
      isWanted: () => mounted,
    );
    if (!mounted) return;
    if (outcome is ConnectSignedIn) {
      widget.onSignedIn?.call();
    } else {
      _showError(describeConnectOutcome(outcome));
    }
  }

  void _showError(String? error) {
    if (error != _error) setState(() => _error = error);
  }
}
