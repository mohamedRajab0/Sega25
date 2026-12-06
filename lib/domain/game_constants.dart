// Central authoritative constants for Sega25.
class GameConstants {
  static const int boardSize = 5;
  static const int cellCount = 25;
  static const int piecesPerPlayer = 12;
  static const int middleIndex = 12; // 5*2+2
  static const int winCaptureThreshold = 0; // opponent has 0

  // Colors used as semantic tokens (presentation reads these)
  static const Set<int> centerIndices = {6, 7, 8, 11, 12, 13, 16, 17, 18};
  static const Set<int> cornerIndices = {0, 4, 20, 24};

  static bool isCenter(int idx) => idx == middleIndex;
  static bool isCorner(int idx) => cornerIndices.contains(idx);
}
