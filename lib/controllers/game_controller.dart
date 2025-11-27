import 'dart:io';

import 'package:flutter/material.dart';
import 'package:path_provider/path_provider.dart';
import 'package:voice_chess/controllers/chess_controller.dart';
import 'package:voice_chess/helper/helper_methods.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import 'package:voice_chess/views/values/colors.dart';

class GameController {
  Function()? onUpdate;
  ChessController chessController;
  String promotionPiece = "";
  String selectedSquare = "";
  int selectedIndex = -1;
  String filename;

  GameController({
    this.onUpdate,
    required this.filename,
    required this.chessController,
  });

  void notify() {
    if (onUpdate != null) onUpdate!();
  }

  void movePiece(int mapIndex, BuildContext context) {
    bool isGameFinish = false;

    if (chessController.legalMoveSquares(selectedSquare).contains(mapIndex)) {
      if (promotionPiece != "") {
        chessController.move(
          selectedSquare,
          convertIndexToSquare(mapIndex),
          promotionPiece,
        );
        promotionPiece = "";
      } else {
        chessController.move(selectedSquare, convertIndexToSquare(mapIndex));
      }
      if (chessController.inCheck) {
        if (chessController.inCheckmate) {
          //print("CHECKMATE");
          isGameFinish = true;
        } else {
          //print("CHECK");
        }
      }
      if (isGameFinish) {
        saveFinishGame(context);
      } else {
        saveUnfinishGame(context);
      }
    }
    selectedIndex = mapIndex;
    selectedSquare = convertIndexToSquare(mapIndex);
  }

  void saveUnfinishGame(BuildContext context) async {
    try {
      final directory = await getApplicationDocumentsDirectory();
      final path = '${directory.path}/unfinish_games';

      if (!Directory(path).existsSync()) {
        Directory(path).createSync(recursive: true);
      }

      final File file;
      if (filename != "") {
        file = File('$path/$filename');
      } else {
        String timestamp = DateTime.now()
            .toLocal()
            .toIso8601String()
            .replaceAll(':', '-');
        file = File('$path/$timestamp.txt');
        filename = '$timestamp.txt';
      }

      String gameState = chessController.fen;

      await file.writeAsString(gameState + ('\n'), mode: FileMode.append);
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            AppLocalizations.of(context)!.errorSave + ' ${chessController.fen}',
          ),
          duration: Duration(seconds: 4),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  void saveFinishGame(BuildContext context) async {
    try {
      final directory = await getApplicationDocumentsDirectory();
      final previousPath = '${directory.path}/unfinish_games';
      final newPath = '${directory.path}/finish_games';

      if (!Directory(newPath).existsSync()) {
        Directory(newPath).createSync(recursive: true);
      }

      File file = File('$previousPath/$filename');
      File newFile = await file.copy('$newPath/$filename');
      await file.delete();

      String gameState = chessController.fen;

      await newFile.writeAsString(gameState + ('\n'), mode: FileMode.append);

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(AppLocalizations.of(context)!.gameSaved),
          duration: Duration(seconds: 4),
          backgroundColor: Colors.green,
        ),
      );

      String winner;
      if (chessController.isWhiteTurn) {
        winner = AppLocalizations.of(context)!.whiteWins;
      } else {
        winner = AppLocalizations.of(context)!.blackWins;
      }

      showDialog(
        context: context,
        builder:
            (context) => AlertDialog(
              title: Text(AppLocalizations.of(context)!.gameOver, style: TextStyle(color: Colors.white70)),
              backgroundColor: backgroundColor,
              content: Text(
                winner, style: TextStyle(color: Colors.white70),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.of(context).pop(),
                  child: Text('Ok', style: TextStyle(color: Colors.white70)),
                ),
              ],
            ),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            AppLocalizations.of(context)!.errorSave + ' ${chessController.fen}',
          ),
          duration: Duration(seconds: 8),
          backgroundColor: Colors.red,
        ),
      );
    }
  }
}
