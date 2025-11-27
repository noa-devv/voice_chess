import 'dart:math' as math;

import 'package:chess/chess.dart';
import 'package:flutter/material.dart';
import 'package:voice_chess/model/chess_piece.dart';
import 'package:voice_chess/views/values/colors.dart';

class PromotionDialog extends StatelessWidget {
  final Color? color;
  final Function(PieceType) onPromote;
  final bool isWhite;

  const PromotionDialog({
    super.key,
    required this.color,
    required this.onPromote,
    required this.isWhite,
  });

  @override
  Widget build(BuildContext context) {
    List<PieceType> pieces = [
      PieceType.QUEEN,
      PieceType.ROOK,
      PieceType.BISHOP,
      PieceType.KNIGHT,
    ];

    return Dialog(
      backgroundColor: Colors.transparent,
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: foregroundColor,
          borderRadius: BorderRadius.circular(8),
          boxShadow: [
            BoxShadow(color: Colors.black26, blurRadius: 4, spreadRadius: 2),
          ],
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          children:
              pieces.map((pieceType) {
                ChessPiece piece = ChessPiece(piece: Piece(pieceType, color!));

                return GestureDetector(
                  onTap: () {
                    onPromote(pieceType);
                    Navigator.of(context).pop(true);
                  },
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 8.0),
                    child: Transform.rotate(
                      angle: isWhite ? 0 : math.pi,
                      child: Image.asset(
                        piece.imagePath,
                        color: piece.isWhite ? Colors.white : Colors.black,
                        width: 50,
                        height: 50,
                      ),
                    ),
                  ),
                );
              }).toList(),
        ),
      ),
    );
  }
}
