import 'package:flutter/material.dart';
import 'package:voice_chess/views/about.dart';
import 'package:voice_chess/views/game_board.dart';
import 'package:voice_chess/views/history_page.dart';
import 'dart:async';
import 'dart:io';
import 'package:path_provider/path_provider.dart';
import 'package:voice_chess/views/values/colors.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: backgroundColor,
      appBar: AppBar(
        backgroundColor: foregroundColor,
        centerTitle: true,
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            const SizedBox(height: 60),
            const Text(
              'Voice Chess',
              style: TextStyle(
                color: Colors.white,
                fontSize: 35,
                fontWeight: FontWeight.bold,
              ),
            ),
            Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const SizedBox(height: 100),
                  _buildButton(AppLocalizations.of(context)!.newGame, () async {
                    String? gameName = await showGameNameDialog(context);
                    if (gameName != null &&
                        gameName.isNotEmpty &&
                        !await doesGameExist(gameName)) {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder:
                              (context) => GameBoard(
                                isViewMode: false,
                                filename: "$gameName.txt",
                              ),
                        ),
                      );
                    }
                  }),
                  _buildButton(
                    AppLocalizations.of(context)!.loadGame,
                    () async {
                      List<File> savedFiles = await getSavedFiles();
                      if (savedFiles.isEmpty) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(
                              AppLocalizations.of(context)!.noUnfinished,
                            ),
                            backgroundColor: Colors.redAccent,
                            duration: const Duration(seconds: 2),
                          ),
                        );
                        return;
                      }

                      Map<String, String> fileData = await showFilePickerDialog(
                        context,
                      );
                      if (fileData["content"]!.isNotEmpty) {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder:
                                (context) => GameBoard(
                                  filename: fileData["fileName"],
                                  loadedBoard: fileData["content"],
                                  isViewMode: false,
                                ),
                          ),
                        );
                      }
                    },
                  ),
                  _buildButton(AppLocalizations.of(context)!.gamesHistory, () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const HistoryPage(),
                      ),
                    );
                  }),
                  _buildButton(AppLocalizations.of(context)!.about, () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const AboutPage(),
                      ),
                    );
                  }),

                  _buildButton(
                    AppLocalizations.of(context)!.clearUnfinished,
                    () async {
                      await deleteAllFilesInFolder("unfinish_games");
                    },
                  ),
                  _buildButton(
                    AppLocalizations.of(context)!.clearFinished,
                    () async {
                      await deleteAllFilesInFolder("finish_games");
                    },
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildButton(String text, VoidCallback onPressed) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10.0, horizontal: 24.0),
      child: SizedBox(
        width: double.infinity,
        child: ElevatedButton(
          style: ElevatedButton.styleFrom(
            foregroundColor: Colors.white,
            backgroundColor: foregroundColor,
            padding: const EdgeInsets.symmetric(vertical: 16),
            textStyle: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
            ),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
          onPressed: onPressed,
          child: Text(text),
        ),
      ),
    );
  }

  Future<bool> doesGameExist(String name) async {
    final baseDir = await getApplicationDocumentsDirectory();
    final folders = ['unfinish_games', 'finish_games'];

    for (final folder in folders) {
      final path = '${baseDir.path}/$folder/$name.txt';
      if (await File(path).exists()) {
        return true;
      }
    }
    return false;
  }

  Future<String?> showGameNameDialog(BuildContext context) async {
    final TextEditingController controller = TextEditingController();
    return showDialog<String>(
      context: context,
      builder: (BuildContext context) {
        String? errorText;

        return StatefulBuilder(
          builder: (context, setState) {
            return AlertDialog(
              backgroundColor: backgroundColor,
              title: Text(
                AppLocalizations.of(context)!.gameName,
                style: TextStyle(color: Colors.white),
              ),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextField(
                    controller: controller,
                    autofocus: true,
                    style: const TextStyle(color: Colors.white),
                    decoration: InputDecoration(
                      hintText: 'Game 1',
                      hintStyle: TextStyle(color: Colors.white54),
                      enabledBorder: const UnderlineInputBorder(
                        borderSide: BorderSide(color: Colors.white38),
                      ),
                      focusedBorder: const UnderlineInputBorder(
                        borderSide: BorderSide(color: Colors.white),
                      ),
                      errorText: errorText,
                    ),
                  ),
                ],
              ),
              actions: <Widget>[
                TextButton(
                  child: Text(
                    AppLocalizations.of(context)!.cancel,
                    style: TextStyle(color: Colors.white70),
                  ),
                  onPressed: () {
                    Navigator.of(context).pop();
                  },
                ),
                TextButton(
                  child: Text(
                    AppLocalizations.of(context)!.create,
                    style: TextStyle(color: Colors.white),
                  ),
                  onPressed: () async {
                    final name = controller.text.trim();
                    if (name.isEmpty) {
                      setState(() {
                        errorText = 'Name cannot be empty';
                      });
                    } else if (await doesGameExist(name)) {
                      setState(() {
                        errorText = 'A game with this name already exists.';
                      });
                    } else {
                      Navigator.of(context).pop(name);
                    }
                  },
                ),
              ],
            );
          },
        );
      },
    );
  }

  Future<List<File>> getSavedFiles() async {
    final appDocumentDirectory = await getApplicationDocumentsDirectory();
    final path = '${appDocumentDirectory.path}/unfinish_games';
    final directory = Directory(path);

    if (!await directory.exists()) {
      await directory.create(recursive: true);
    }

    final files = directory.listSync().whereType<File>().toList();
    return files;
  }

  Future<void> deleteAllFilesInFolder(String selectedFolder) async {
    final directory = await getApplicationDocumentsDirectory();
    final path = '${directory.path}/$selectedFolder';
    final folder = Directory(path);

    if (await folder.exists()) {
      final files = folder.listSync();
      for (var file in files) {
        if (file is File) {
          await file.delete();
        }
      }
    }
  }

  Future<Map<String, String>> showFilePickerDialog(BuildContext context) async {
    List<File> files = await getSavedFiles();

    return await showDialog<Map<String, String>>(
          context: context,
          builder: (BuildContext context) {
            return StatefulBuilder(
              builder: (context, setState) {
                return AlertDialog(
                  backgroundColor: backgroundColor,
                  title: Text(
                    AppLocalizations.of(context)!.selectFile,
                    style: const TextStyle(color: Colors.white),
                  ),
                  content: SizedBox(
                    width: double.maxFinite,
                    child:
                        files.isEmpty
                            ? Text(
                              AppLocalizations.of(context)!.noUnfinished,
                              style: const TextStyle(color: Colors.white70),
                            )
                            : ListView.builder(
                              shrinkWrap: true,
                              itemCount: files.length,
                              itemBuilder: (context, index) {
                                String fullName =
                                    files[index].path.split('/').last;
                                String displayName = fullName.replaceAll(
                                  RegExp(r'\.txt$', caseSensitive: false),
                                  '',
                                );

                                return ListTile(
                                  title: Text(
                                    displayName,
                                    style: const TextStyle(color: Colors.white),
                                  ),
                                  trailing: IconButton(
                                    icon: const Icon(
                                      Icons.delete,
                                      color: Colors.redAccent,
                                    ),
                                    onPressed: () async {
                                      await files[index].delete();
                                      setState(() {
                                        files.removeAt(index);
                                      });
                                    },
                                  ),
                                  onTap: () async {
                                    List<String> lines =
                                        await files[index].readAsLines();
                                    String content =
                                        lines.isNotEmpty ? lines.last : "";
                                    Navigator.pop(context, {
                                      "fileName": fullName,
                                      "content": content,
                                    });
                                  },
                                );
                              },
                            ),
                  ),
                );
              },
            );
          },
        ) ??
        {"fileName": "", "content": ""};
  }
}
