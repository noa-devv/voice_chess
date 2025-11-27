import 'package:chess/chess.dart';

class Game {
  late Chess chess;

  Game() {
    chess = Chess();
  }

  String get ascii => chess.ascii;
  String get fen => chess.fen;
  String get pgn => chess.pgn();
  Chess get game => chess;

  bool load(String fen) {
    return chess.load(fen, check_validity: true);
  }

  List<Move> legalMove(String square) {
    Map options = {"legal": true, "square": square};
    return chess.generate_moves(options);
  }

  void makeMove(int from, int to, [String? promotion]) {
    Move nextMove = chess.build_move(chess.board, from, to, (promotion == null) ? 0 : 18 , Chess.PIECE_TYPES[promotion]);

    if (nextMove != null) {
      chess.make_move(nextMove);
    } else {
      //print("Invalid: $from → $to");
    }
  }

}
