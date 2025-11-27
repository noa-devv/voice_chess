import 'package:flutter/material.dart';

class ReplayControls extends StatelessWidget {
  final VoidCallback onPrevious;
  final VoidCallback onPlay;
  final VoidCallback onPause;
  final VoidCallback onNext;

  const ReplayControls({
    super.key,
    required this.onPrevious,
    required this.onPlay,
    required this.onPause,
    required this.onNext,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          IconButton(
            icon: const Icon(Icons.skip_previous),
            iconSize: 40,
            onPressed: onPrevious,
          ),
          IconButton(
            icon: const Icon(Icons.play_arrow),
            iconSize: 40,
            onPressed: onPlay,
          ),
          IconButton(
            icon: const Icon(Icons.pause),
            iconSize: 40,
            onPressed: onPause,
          ),
          IconButton(
            icon: const Icon(Icons.skip_next),
            iconSize: 40,
            onPressed: onNext,
          ),
        ],
      ),
    );
  }
}
