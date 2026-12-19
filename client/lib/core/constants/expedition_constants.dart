/// Centralized gameplay and scene constants for Torch Together.
///
/// Values align with `Torch_Together_UI_UX_Design.md` (Section 2 & 6.4).
abstract final class ExpeditionConstants {
  /// Fixed 16:9 aspect ratio for the main expedition scene.
  static const double sceneAspectRatio = 16 / 9;

  /// Total round duration in seconds.
  static const int roundDurationSeconds = 90;

  /// Total round duration as a [Duration].
  static const Duration roundDuration = Duration(seconds: roundDurationSeconds);

  /// Maximum number of players supported in a single expedition room.
  static const int maxPlayers = 12;

  /// Minimum number of players required to start an expedition.
  static const int minPlayersToStart = 2;

  /// Expected host frame update frequency in frames per second.
  static const int hostTargetFps = 15;

  /// Approximate interval between host frame updates (~66.67 ms at 15 FPS).
  static const Duration hostFrameInterval = Duration(microseconds: 66667);

  /// Minimum normalized scene coordinate.
  static const double normalizedMin = 0.0;

  /// Maximum normalized scene coordinate.
  static const double normalizedMax = 1.0;

  /// Default torch reveal circle radius as a fraction of the 16:9 scene width
  /// (4.3% radius / 8.6% diameter, reduced ~28% from 6.0% radius).
  static const double defaultTorchRadiusFactor = 0.043;
}
