// Demo Mode Restriction Exception
class DemoModeRestrictedException implements Exception {
  final String action;

  const DemoModeRestrictedException(this.action);

  @override
  String toString() =>
      '$action is disabled in Demo Mode. Explore sample data safely without modifying live records.';
}
