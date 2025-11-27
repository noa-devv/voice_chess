import 'dart:io';

import 'package:path_provider/path_provider.dart';
import 'package:voice_chess/controllers/chess_controller.dart';

class ReplayController {
  Function()? onUpdate;
  bool isViewMode;
  String filename;
  List<String> replayMoves = [];
  int currentMoveIndex = 0;
  bool isPlaying = false;
  ChessController chessController;

  ReplayController({
    this.onUpdate,
    required this.isViewMode,
    required this.filename,
    required this.chessController,
  });

  void notify() {
    if (onUpdate != null) onUpdate!();
  }

  Future<void> loadReplayFile() async {
    if (!isViewMode || filename == null) return;

    final appDocumentDirectory = await getApplicationDocumentsDirectory();
    final path = '${appDocumentDirectory.path}/finish_games/$filename';
    final file = File(path);

    if (!await file.exists()) return;

    replayMoves = await file.readAsLines();
    currentMoveIndex = 0;
    if (replayMoves.isNotEmpty) {
      chessController.loadFen(replayMoves[0]);
    }
    notify();
  }

  void startAutoPlay() async {
    if (isPlaying) return;
    isPlaying = true;

    while (isPlaying && currentMoveIndex < replayMoves.length) {
      chessController.loadFen(replayMoves[currentMoveIndex]);
      notify();
      currentMoveIndex++;
      await Future.delayed(Duration(seconds: 1));
    }

    isPlaying = false;
    notify();
  }

  void pauseAutoPlay() {
    isPlaying = false;
  }

  void previousMove() {
    pauseAutoPlay();
    if (currentMoveIndex > 0) {
      currentMoveIndex--;
      chessController.loadFen(replayMoves[currentMoveIndex]);
    }
    notify();
  }

  void nextMove() {
    pauseAutoPlay();
    if (currentMoveIndex < replayMoves.length - 1) {
      currentMoveIndex++;
      chessController.loadFen(replayMoves[currentMoveIndex]);
    }
    notify();
  }
}
