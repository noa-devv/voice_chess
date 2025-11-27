import 'package:chess/chess.dart';
import 'package:voice_chess/model/game.dart';

class ChessController {
  late Game gameModel;
  Function()? onUpdate;

  ChessController({this.onUpdate}) {
    gameModel = Game();
  }

  void notify() {
    if (onUpdate != null) onUpdate!();
  }

  List<Move> legalMoves(String square) {
    List<Move> moves = gameModel.legalMove(square);
    return moves;
  }

  List<int> legalMoveSquares(String square) {
    List moves = gameModel.legalMove(square);
    List<int> legalSquares = [];
    for (var move in moves) {
      legalSquares.add(move.to);
    }
    return legalSquares;
  }

  bool isPromotion(String square) {
    List moves = gameModel.legalMove(square);
    for (var move in moves) {
      if (move.promotion != null) {
        return true;
      }
    }
    return false;
  }

  void move(String from, String to, [String? promotion]) {
    gameModel.makeMove(squares[from], squares[to], promotion);
    notify();
  }

  Move getMoveFromSquare(String square, List<Move> moves) {
    Move move = moves.firstWhere((move) => move.from == Chess.SQUARES[square]);
    return move;
  }

  bool loadFen(fen) {
    return gameModel.game.load(fen, check_validity: true);
  }

  bool get inCheck => gameModel.game.in_check;
  bool get inCheckmate => gameModel.game.in_checkmate;
  String get ascii => gameModel.ascii;
  String get fen => gameModel.fen;
  String get pgn => gameModel.pgn;
  Chess get chess => gameModel.game;
  Map get squares => Chess.SQUARES;
  bool get isWhiteTurn => gameModel.game.turn == Color.WHITE;
}
