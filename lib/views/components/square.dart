import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:voice_chess/model/chess_piece.dart';
import 'package:voice_chess/views/values/colors.dart';

class Square extends StatelessWidget {
  final bool isWhite;
  final ChessPiece? piece;
  final bool isSelected;
  final void Function()? onTap;
  final String legalMove;
  final String? letterLabel;
  final String? numberLabel;
  final bool isWhiteTurn;
  final bool? rotateLabel;

  const Square({
    super.key,
    required this.isWhite,
    required this.piece,
    required this.isSelected,
    required this.onTap,
    required this.legalMove,
    required this.isWhiteTurn,
    this.letterLabel,
    this.numberLabel,
    this.rotateLabel,
  });

  @override
  Widget build(BuildContext context) {
    Color? squareColor = (isWhite ? foregroundColor : backgroundColor);
    if (isSelected) {
      squareColor = Colors.indigoAccent.withAlpha(200);
    } else if (legalMove != '') {
      squareColor =
          (piece == null)
              ? (isWhite
                  ? Colors.greenAccent.withAlpha(200)
                  : Colors.greenAccent.withAlpha(140))
              : Colors.redAccent.withAlpha(200);
    }
    return GestureDetector(
      onTap: onTap,
      child: Stack(
        children: [
          Container(
            color: squareColor,
            child:
                piece != null
                    ? Transform.rotate(
                      angle: isWhiteTurn ? 0 : math.pi,
                      child: Image.asset(
                        piece!.imagePath,
                        color: piece!.isWhite ? Colors.white : Colors.black,
                      ),
                    )
                    : null,
          ),
          if (legalMove != '' && piece == null)
            Positioned(
              child: Transform.rotate(
                angle: isWhiteTurn ? 0 : math.pi,
                child: Center(
                  child: Text(
                    legalMove,
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: backgroundColor,
                    ),
                  ),
                ),
              ),
            ),

          if (numberLabel != null)
            Positioned(
              top: 2,
              left: 2,
              child: Text(
                numberLabel!,
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                  color: isWhite ? backgroundColor : foregroundColor,
                ),
              ),
            ),
          if (letterLabel != null)
            Positioned(
              bottom: 2,
              right: 2,
              child: Text(
                letterLabel!,
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                  color: isWhite ? backgroundColor : foregroundColor,
                ),
              ),
            ),
        ],
      ),
    );
  }
}
