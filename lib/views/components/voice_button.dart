import 'dart:math' as math;
import 'package:avatar_glow/avatar_glow.dart';
import 'package:flutter/material.dart';
import 'package:voice_chess/views/values/colors.dart';

class VoiceButton extends StatelessWidget {
  final bool isWhiteTurnAndNotFlipPiece;
  final bool isListening;
  final VoidCallback onToggleListening;

  const VoiceButton({
    super.key,
    required this.isWhiteTurnAndNotFlipPiece,
    required this.isListening,
    required this.onToggleListening,
  });

  @override
  Widget build(BuildContext context) {
    return Positioned(
      bottom: isWhiteTurnAndNotFlipPiece ? 20 : null,
      top: isWhiteTurnAndNotFlipPiece ? null : 20,
      left: isWhiteTurnAndNotFlipPiece ? null : 30,
      right: isWhiteTurnAndNotFlipPiece ? 30 : null,
      child: AvatarGlow(
        glowColor: Colors.blueAccent,
        animate: isListening,
        duration: const Duration(milliseconds: 1500),
        repeat: true,
        child: FloatingActionButton(
          backgroundColor: foregroundColor,
          onPressed: onToggleListening,
          child: Transform.rotate(
            angle: isWhiteTurnAndNotFlipPiece ? 0 : math.pi,
            child: Icon(
              isListening ? Icons.mic : Icons.mic_none,
              size: 30,
              color: Colors.white,
            ),
          ),
        ),
      ),
    );
  }
}
