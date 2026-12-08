abstract interface class BatteryOptimizationPlatform {
  // Whether the system already ignores battery optimizations for the app
  Future<bool> isIgnoringBatteryOptimizations();

  // Asks for the exemption; true when the system granted it
  Future<bool> requestIgnoreBatteryOptimizations();
}
