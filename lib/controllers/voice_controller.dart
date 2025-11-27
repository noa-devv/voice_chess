import 'package:voice_chess/helper/homophones.dart';
import 'package:voice_chess/model/voice.dart';

class VoiceController {
  late Voice model;
  String lastDetectedKeyword = "";
  Function()? onUpdate;

  late List<String> keywords = [
    for (var file in ['a', 'b', 'c', 'd', 'e', 'f', 'g', 'h'])
      for (var rank in [1, 2, 3, 4, 5, 6, 7, 8]) "$file$rank",
  ];

  VoiceController({this.onUpdate}) {
    model = Voice();
  }

  void notify() {
    if (onUpdate != null) onUpdate!();
  }

  Future<void> toggleListening() async {
    resetKeyword();
    if (!model.isListening) {
      notify();
      bool initialized = await model.initialize();
      if (initialized) {
        model.startListening((text) {
          _checkForKeyword(text);
          notify();
        });
      }
    } else {
      model.stopListening();
    }
  }

  void _checkForKeyword(String text) {
    text = text.toLowerCase();

    homophones.forEach((incorrect, correct) {
      if (text.contains(incorrect)) {
        text = text.replaceAll(incorrect, correct);
      }
    });

    List<String> words = text.split(" ");
    for (String word in words) {
      if (keywords.contains(word)) {
        lastDetectedKeyword = word;
        break;
      }
    }
  }

  void resetKeyword() {
    lastDetectedKeyword = "";
  }

  String get recognizedText => model.recognizedText;
  String get detectedKeyword => lastDetectedKeyword;
  bool get isListening => model.isListening;
}
