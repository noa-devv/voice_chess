import 'package:speech_to_text/speech_to_text.dart' as stt;

class Voice {
  late stt.SpeechToText speechToText;
  bool isSttListening = false;
  String text = "";

  Voice() {
    speechToText = stt.SpeechToText();
  }

  Future<bool> initialize() async {
    bool available = await speechToText.initialize(
      onStatus: (status) {
        if (status == "notListening") {
          isSttListening = false;
        } else if (status == "listening") {
          isSttListening = true;
        }
      },
    );
    return available;
  }

  void startListening(Function(String) onResult) {
    isSttListening = true;
    speechToText.listen(
      localeId: "fr-FR",
      listenOptions: stt.SpeechListenOptions(listenMode: stt.ListenMode.search),
      onResult: (result) {
        text = result.recognizedWords;
        onResult(text);
      },
    );
  }

  void stopListening() {
    speechToText.stop();
    isSttListening = false;
  }

  String get recognizedText => text;
  bool get isListening => isSttListening;
}