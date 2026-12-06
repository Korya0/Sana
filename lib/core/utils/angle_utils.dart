class AngleUtils {
  AngleUtils._();

  static const double _fullTurn = 360.0;
  static const double _halfTurn = 180.0;

  // Normalizes to [0, 360)
  static double normalize(double degrees) =>
      ((degrees % _fullTurn) + _fullTurn) % _fullTurn;

  // Shortest signed turn in [-180, 180)
  static double shortestTurn(double degrees) =>
      normalize(degrees + _halfTurn) - _halfTurn;
}
