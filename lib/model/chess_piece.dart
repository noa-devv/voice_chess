import 'package:chess/chess.dart';


class ChessPiece {
  final Piece? piece;
  late String imagePath;
  late bool isWhite;

  ChessPiece({
    required this.piece,
  }) : imagePath = 'lib/images/pieces/${piece?.type.toString()}.png', isWhite = piece?.color == Color.WHITE;
}
