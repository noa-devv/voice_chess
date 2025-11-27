import 'package:flutter/material.dart';
import 'package:voice_chess/model/chess_piece.dart';
import 'package:voice_chess/views/components/dead_piece.dart';

class TakenPieces extends StatelessWidget {
  final List<ChessPiece> pieces;
  final bool isWhite;

  const TakenPieces({
    super.key,
    required this.pieces,
    required this.isWhite,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: GridView.builder(
        itemCount: pieces.length,
        physics: const NeverScrollableScrollPhysics(),
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 8,
        ),
        itemBuilder: (context, index) => DeadPiece(
          imagePath: pieces[index].imagePath,
          isWhite: isWhite,
        ),
      ),
    );
  }
}
