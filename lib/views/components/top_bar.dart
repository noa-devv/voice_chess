import 'package:flutter/material.dart';
import 'package:voice_chess/views/values/colors.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';

class TopBar extends StatelessWidget implements PreferredSizeWidget {
  final bool isViewMode;
  final bool isSwitched;
  final Function(bool) onSwitchChanged;
  final VoidCallback pauseAutoPlay;

  const TopBar({
    super.key,
    required this.isViewMode,
    required this.isSwitched,
    required this.onSwitchChanged,
    required this.pauseAutoPlay
  });

  void _showExitConfirmationDialog(BuildContext context) {
    if(isViewMode) {
      pauseAutoPlay();
      Navigator.of(context).pop();
      return;
    }
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          backgroundColor: backgroundColor,
          title: Text(
            AppLocalizations.of(context)!.quitGame,
            style: TextStyle(color: Colors.white70),
            ),
          content: Text(
            AppLocalizations.of(context)!.areYouSureQuit,
            style: TextStyle(color: Colors.white70),
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();
              },
              child: Text(
                AppLocalizations.of(context)!.cancel,
                style: TextStyle(color: Colors.white70),
                ),
            ),
            TextButton(
              onPressed: () {
                pauseAutoPlay();
                Navigator.of(context).pop();
                Navigator.of(context).pop();
              },
              child: Text(
                AppLocalizations.of(context)!.quit,
                style: TextStyle(color: Colors.white70),
                ),
            ),
          ],
        );
      },
    );
  }

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);

  @override
  Widget build(BuildContext context) {
    return AppBar(
      backgroundColor: foregroundColor,
      leading: IconButton(
        icon: const Icon(Icons.arrow_back),
        onPressed: () => _showExitConfirmationDialog(context),
      ),
      actions: [
        if (!isViewMode)
          Padding(
            padding: const EdgeInsets.only(right: 12.0),
            child: Row(
              children: [
                Switch(
                  value: isSwitched,
                  onChanged: onSwitchChanged,
                  activeColor: foregroundColor,
                  activeTrackColor: backgroundColor,
                  inactiveThumbColor: backgroundColor,
                  inactiveTrackColor: foregroundColor,
                ),
              ],
            ),
          ),
      ],
    );
  }
}
