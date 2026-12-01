/// Build-time API configuration, set with `--dart-define`:
///
/// * `API_BASE_URL` - base URL of the recipe API. Defaults to RapidAPI Yummly.
///   Point it at the flutter-eats-api Express server, e.g.
///   `--dart-define=API_BASE_URL=http://10.0.2.2:3000` (Android emulator).
/// * `RAPIDAPI_KEY` - only needed when talking to RapidAPI directly.
class ApiConfig {
  static const String baseUrl = String.fromEnvironment('API_BASE_URL',
      defaultValue: 'https://yummly2.p.rapidapi.com');
  static const String rapidApiKey = String.fromEnvironment('RAPIDAPI_KEY');

  static const String feedPath = '/feeds/list';
  static const String defaultQuery = 'chicken soup';

  /// Whether [baseUrl] is RapidAPI (which requires the key headers).
  static bool get usesRapidApi => Uri.parse(baseUrl).host.endsWith('rapidapi.com');
}
