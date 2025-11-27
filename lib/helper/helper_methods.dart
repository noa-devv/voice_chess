bool isWhite(int index) {
  int x = index ~/ 8;
  int y = index % 8;

  bool isWhite = (x + y) % 2 == 0;

  return isWhite;
}

String numberToLetter(int number) {
  return String.fromCharCode(97 + number);
}

int convertToIndex(int col, int row) {
  return row * 16 + col;
}

List<int> convertToRowCol(int index) {
  int row = index ~/ 16;
  int col = index % 16;
  return [col, row];
}

int convertIndexToMap(int index) {
  int row = index ~/ 8;
  int col = index % 8;
  return (row * 16) + col;
}

int convertMapToIndex(int index) {
  int row = index ~/ 16;
  int col = index % 16;
  return (row * 8) + col;
}


final Map<int, String> indexToSquareMap = {
  for (int i = 0; i < 8; i++) 
    for (int j = 0; j < 8; j++) 
      (i * 16 + j): '${String.fromCharCode('a'.codeUnitAt(0) + j)}${8 - i}'
};

String convertIndexToSquare(int index) {
  return indexToSquareMap[index] ?? '';
}
