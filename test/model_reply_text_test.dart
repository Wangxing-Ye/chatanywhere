import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:chatanywhere/features/chat/model_reply_text.dart';

void main() {
  test('emphasis markers become bold pieces', () {
    final pieces = modelReplyPieces(
      '开头\n**1. 多余**\n***未知的领域**: 仍在\n**未闭合',
    );
    expect(pieces.map((piece) => piece.text).join(), '开头\n1. 多余\n未知的领域: 仍在\n**未闭合');
    expect(pieces.where((piece) => piece.strong).map((piece) => piece.text), [
      '1. 多余',
      '未知的领域',
    ]);
  });

  test('plain replies stay one piece', () {
    final pieces = modelReplyPieces('Reply 1');
    expect(pieces, hasLength(1));
    expect(pieces.single.text, 'Reply 1');
    expect(pieces.single.strong, isFalse);
  });

  testWidgets('a chat-style reply hides the asterisks', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(body: ModelReplyText('**未知的领域**: 仍在探索')),
      ),
    );
    expect(find.text('未知的领域: 仍在探索'), findsOneWidget);
    expect(find.textContaining('**'), findsNothing);
  });
}
