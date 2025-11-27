import 'package:flutter/material.dart';
import 'package:voice_chess/controllers/game_controller.dart';
import 'package:voice_chess/controllers/replay_controller.dart';
import 'package:voice_chess/controllers/voice_controller.dart';
import 'package:voice_chess/model/chess_piece.dart';
import 'package:voice_chess/views/components/promotion_dialog.dart';
import 'package:voice_chess/helper/helper_methods.dart';
import 'package:voice_chess/views/components/board_grid.dart';
import 'package:voice_chess/views/components/replay_controls.dart';
import 'package:voice_chess/views/components/taken_pieces.dart';
import 'package:voice_chess/views/components/top_bar.dart';
import 'package:voice_chess/views/components/voice_button.dart';
import 'package:voice_chess/views/values/colors.dart';
import 'package:voice_chess/controllers/chess_controller.dart';

class GameBoard extends StatefulWidget {
  final String? loadedBoard;
  final String? filename;
  final bool isViewMode;

  const GameBoard({
    super.key,
    this.filename,
    this.loadedBoard,
    required this.isViewMode,
  });

  @override
  State<GameBoard> createState() => _GameBoardState();
}

class _GameBoardState extends State<GameBoard> {
  late ChessController chessController;
  late VoiceController voiceController;
  late ReplayController replayController;
  late GameController gameController;

  ChessPiece? selectedPiece;

  String? loadedBoard = "";
  String? filename = "";

  List<ChessPiece> whitePieceTaken = [];
  List<ChessPiece> blackPieceTaken = [];

  bool isSwitched = false;

  @override
  void initState() {
    super.initState();
    chessController = ChessController(onUpdate: () => setState(() {}));
    voiceController = VoiceController(
      onUpdate:
          () => setState(() {
            //print("VoiceController: ${voiceController.lastDetectedKeyword}");
            if (voiceController.lastDetectedKeyword != "") {
              int mapIndex =
                  chessController.squares[voiceController.lastDetectedKeyword];
              gameController.movePiece(mapIndex, context);
              _showPromotionDialog(mapIndex);
            }
          }),
    );

    replayController = ReplayController(
      onUpdate: () => setState(() {}),
      isViewMode: widget.isViewMode,
      filename: widget.filename ?? '',
      chessController: chessController,
    );

    gameController = GameController(
      onUpdate: () => setState(() {}),
      filename: widget.filename ?? '',
      chessController: chessController,
    );

    if (widget.isViewMode) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        replayController.loadReplayFile();
      });
    } else {
      if (widget.loadedBoard != null && !widget.isViewMode) {
        chessController.loadFen(widget.loadedBoard);
      } else {
        gameController.saveUnfinishGame(
          context,
        ); //créer un fichier si n'existe pas
      }
    }
  }

  void _showPromotionDialog(int mapIndex) {
    setState(() {
      if (chessController.chess.board[mapIndex] != null) {
        gameController.promotionPiece = "";
        if (chessController.isPromotion(gameController.selectedSquare)) {
          showDialog(
            context: context,
            builder: (BuildContext context) {
              return PromotionDialog(
                isWhite: _isWhiteTurnAndNotFlipPiece(),
                color: chessController.chess.board[mapIndex]?.color,
                onPromote: (pieceType) {
                  gameController.promotionPiece = pieceType.toString();
                },
              );
            },
          ).then((value) {
            if (value == null) {
              gameController.promotionPiece = "";
            }
          });
        }
      }
    });
  }

  void _pieceSelected(int mapIndex) {
    if (widget.isViewMode) return;
    gameController.movePiece(mapIndex, context);
    _showPromotionDialog(mapIndex);
  }

  bool _isWhiteTurnAndNotFlipPiece() {
    if (widget.isViewMode) return true;
    if (isSwitched) return chessController.isWhiteTurn;
    return true;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: TopBar(
        isViewMode: widget.isViewMode,
        isSwitched: isSwitched,
        onSwitchChanged: (value) {
          setState(() {
            isSwitched = value;
          });
        },
        pauseAutoPlay: replayController.pauseAutoPlay,
      ),
      backgroundColor: backgroundColor,
      body: Stack(
        children: [
          Column(
            children: [
              TakenPieces(pieces: whitePieceTaken, isWhite: true),

              ChessBoard(
                selectedIndex: gameController.selectedIndex,
                selectedSquare: gameController.selectedSquare,
                pieceSelected: _pieceSelected,
                isWhiteTurnAndNotFlipPiece: _isWhiteTurnAndNotFlipPiece,
                isWhite: isWhite,
                chessController: chessController,
              ),

              TakenPieces(pieces: blackPieceTaken, isWhite: false),
              if (widget.isViewMode)
                ReplayControls(
                  onPrevious: replayController.previousMove,
                  onPlay: replayController.startAutoPlay,
                  onPause: replayController.pauseAutoPlay,
                  onNext: replayController.nextMove,
                ),
            ],
          ),

          if (!widget.isViewMode)
            VoiceButton(
              isWhiteTurnAndNotFlipPiece: _isWhiteTurnAndNotFlipPiece(),
              isListening: voiceController.isListening,
              onToggleListening: voiceController.toggleListening,
            ),
        ],
      ),
    );
  }
}