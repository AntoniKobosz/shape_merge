/// Stałe świata gry. Symulacja działa w jednostkach logicznych,
/// a przy rysowaniu świat jest skalowany do rozmiaru widgetu.
abstract final class GameConstants {
  static const double worldWidth = 1000;
  static const double worldHeight = 1600;

  /// Prędkość obrotu zewnętrznego pierścienia (rad/s).
  static const double baseAngularSpeed = 0.9;

  /// Każdy kolejny (wewnętrzny) pierścień kręci się tyle razy wolniej.
  static const double ringSpeedFactor = 0.6;

  /// Promień pierścienia względem jego zewnętrznego sąsiada.
  static const double ringRadiusFactor = 0.72;

  /// Czy sąsiednie pierścienie mają obracać się w przeciwne strony.
  static const bool alternateRingDirection = true;
}
