import 'package:flutter/material.dart';
import 'dart:io';
import 'package:path_provider/path_provider.dart';
import 'package:voice_chess/views/game_board.dart';
import 'package:voice_chess/views/values/colors.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';

class HistoryPage extends StatefulWidget {
  const HistoryPage({super.key});

  @override
  State<HistoryPage> createState() => _HistoryPageState();
}

class _HistoryPageState extends State<HistoryPage> {
  List<String> gameFiles = [];

  @override
  void initState() {
    super.initState();
    _loadFinishedGames();
  }

  Future<void> _loadFinishedGames() async {
    final directory = await getApplicationDocumentsDirectory();
    final path = '${directory.path}/finish_games';
    final dir = Directory(path);

    if (await dir.exists()) {
      setState(() {
        gameFiles =
            dir
                .listSync()
                .whereType<File>()
                .map((file) => file.path.split('/').last)
                .toList();
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: backgroundColor,
      appBar: AppBar(
        title: Text(
          AppLocalizations.of(context)!.gamesHistory,
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
        backgroundColor: foregroundColor,
        centerTitle: true,
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: Center(
        child:
            gameFiles.isEmpty
                ? Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Text(
                    AppLocalizations.of(context)!.noFinished,
                    style: TextStyle(color: Colors.white, fontSize: 18),
                  ),
                )
                : ListView.separated(
                  padding: const EdgeInsets.all(8),
                  itemCount: gameFiles.length,
                  itemBuilder: (BuildContext context, int index) {
                    final fileName = gameFiles[index];
                    return HistoryWidget(
                      name: fileName,
                      onDelete: () async {
                        final directory = await getApplicationDocumentsDirectory();
                        final filePath = '${directory.path}/finish_games/$fileName';
                        final file = File(filePath);
                        if (await file.exists()) {
                          await file.delete();
                          setState(() {
                            gameFiles.removeAt(index);
                          });
                        }
                      },
                    );
                  },
                  separatorBuilder:
                      (BuildContext context, int index) =>
                          const SizedBox(height: 5),
                ),
      ),
    );
  }
}

class HistoryWidget extends StatelessWidget {
  const HistoryWidget({
    super.key,
    required this.name,
    required this.onDelete,
  });

  final String name;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    return Card(
      color: foregroundColor,
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            Text(
              name.substring(0,name.length-4),
              style: const TextStyle(
                fontSize: 16,
                color: Colors.white,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 10),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: backgroundColor,
                    padding: const EdgeInsets.symmetric(
                        vertical: 12, horizontal: 24),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                  child: Text(
                    AppLocalizations.of(context)!.viewGame,
                    style: TextStyle(color: Colors.white, fontSize: 14),
                  ),
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) =>
                            GameBoard(filename: name, isViewMode: true),
                      ),
                    );
                  },
                ),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.redAccent,
                    padding: const EdgeInsets.symmetric(
                        vertical: 12, horizontal: 24),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                  child: Text(
                    AppLocalizations.of(context)!.delete,
                    style: TextStyle(color: Colors.white, fontSize: 14),
                  ),
                  onPressed: () async {
                    bool confirm = await showDeleteConfirmationDialog(context);
                    if (confirm) onDelete();
                  },
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Future<bool> showDeleteConfirmationDialog(BuildContext context) async {
    return await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: backgroundColor,
        title: Text(
          AppLocalizations.of(context)!.areYouSure,
          style: TextStyle(color: Colors.white),
        ),
        content: Text(
          AppLocalizations.of(context)!.permanentlyDelete,
          style: TextStyle(color: Colors.white70),
        ),
        actions: [
          TextButton(
            child: Text(AppLocalizations.of(context)!.cancel, style: TextStyle(color: Colors.white70)),
            onPressed: () => Navigator.pop(context, false),
          ),
          TextButton(
            child: Text(AppLocalizations.of(context)!.delete, style: TextStyle(color: Colors.red)),
            onPressed: () => Navigator.pop(context, true),
          ),
        ],
      ),
    ) ??
    false;
  }
}
