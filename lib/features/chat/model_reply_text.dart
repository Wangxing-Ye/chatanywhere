import 'package:flutter/material.dart';

/// One visible piece of a model reply. [strong] is text the model wrapped in
/// `**` or `***` markers.
class ModelReplyPiece {
  const ModelReplyPiece(this.text, {this.strong = false});

  final String text;
  final bool strong;
}

final _emphasis = RegExp(r'\*{2,3}([^*]+?)\*{2,3}');

/// Turns markdown emphasis into pieces. Unclosed markers stay as written so a
/// reply that is still streaming does not hide its tail.
List<ModelReplyPiece> modelReplyPieces(String text) {
  final pieces = <ModelReplyPiece>[];
  var start = 0;
  for (final match in _emphasis.allMatches(text)) {
    if (match.start > start) {
      pieces.add(ModelReplyPiece(text.substring(start, match.start)));
    }
    final inner = match.group(1);
    if (inner != null && inner.isNotEmpty) {
      pieces.add(ModelReplyPiece(inner, strong: true));
    }
    start = match.end;
  }
  if (start < text.length) {
    pieces.add(ModelReplyPiece(text.substring(start)));
  }
  if (pieces.isEmpty) pieces.add(ModelReplyPiece(text));
  return pieces;
}

/// Selectable model reply. Emphasis markers are shown as bold text.
class ModelReplyText extends StatelessWidget {
  const ModelReplyText(this.text, {super.key, this.style});

  final String text;
  final TextStyle? style;

  @override
  Widget build(BuildContext context) {
    final base = style ?? DefaultTextStyle.of(context).style;
    final strong = base.copyWith(fontWeight: FontWeight.w600);
    return SelectableText.rich(
      TextSpan(
        style: base,
        children: [
          for (final piece in modelReplyPieces(text))
            TextSpan(text: piece.text, style: piece.strong ? strong : null),
        ],
      ),
    );
  }
}
