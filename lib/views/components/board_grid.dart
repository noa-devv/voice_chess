import 'package:flutter/material.dart';
import 'package:voice_chess/controllers/chess_controller.dart';
import 'package:voice_chess/helper/helper_methods.dart';
import 'package:voice_chess/model/chess_piece.dart';
import 'package:voice_chess/views/components/square.dart';


class ChessBoard extends StatelessWidget {
  final int selectedIndex;
  final String selectedSquare;
  final Function(int) pieceSelected;
  final bool Function() isWhiteTurnAndNotFlipPiece;
  final bool Function(int) isWhite;
  final ChessController chessController;

  const ChessBoard({
    super.key,
    required this.selectedIndex,
    required this.selectedSquare,
    required this.pieceSelected,
    required this.isWhiteTurnAndNotFlipPiece,
    required this.isWhite,
    required this.chessController,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      flex: 4,
      child: GridView.builder(
        itemCount: 64,
        physics: const NeverScrollableScrollPhysics(),
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 8,
        ),
        itemBuilder: (context, index) {
          int row = index ~/ 8;
          int col = index % 8;
          int mapIndex = convertIndexToMap(index);
          bool isSelected = selectedIndex == mapIndex;
          String legalMove = "";

          if (chessController
              .legalMoveSquares(selectedSquare)
              .contains(mapIndex)) {
            legalMove = convertIndexToSquare(mapIndex);
          }

          return Square(
            isWhite: isWhite(index),
            piece: chessController.chess.board[mapIndex] != null
                ? ChessPiece(piece: chessController.chess.board[mapIndex])
                : null,
            isSelected: isSelected,
            onTap: () => pieceSelected(mapIndex),
            legalMove: legalMove,
            numberLabel: (col == 0) ? (8 - row).toString() : null,
            letterLabel: (row == 7) ? numberToLetter(col) : null,
            isWhiteTurn: isWhiteTurnAndNotFlipPiece(),
          );
        },
      ),
    );
  }
}
