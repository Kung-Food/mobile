import 'package:flutter/widgets.dart';
import 'package:kung_food/ui/app_text.dart';

/// A recipe's notes: one as text, several numbered.
class NoteList extends StatelessWidget {
  const NoteList(this.notes, {super.key});

  final List<String> notes;

  @override
  Widget build(BuildContext context) {
    final style = AppText.read(context).body.copyWith(fontSize: 17);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final (at, note) in notes.indexed)
          Padding(
            padding: const EdgeInsets.only(top: 4, bottom: 8),
            child: notes.length == 1
                ? Text(note, style: style)
                : MergeSemantics(
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('${at + 1}. ', style: style),
                        Expanded(child: Text(note, style: style)),
                      ],
                    ),
                  ),
          ),
      ],
    );
  }
}
