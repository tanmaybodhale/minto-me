enum AppEnv { dev, staging, prod }

/// TODO: replace [baseUrl] once the backend audit (docs/backend_api_map.md)
/// confirms the actual dev/staging/prod URLs. Do not ship with a guessed
/// localhost URL.
class ApiConfig {
  const ApiConfig._();

  static const AppEnv currentEnv = AppEnv.dev;

  static const Map<AppEnv, String> _baseUrls = {
    AppEnv.dev: 'http://10.0.2.2:5000/api',
    AppEnv.staging: 'https://staging.shivkrupaemporium.in/api',
    AppEnv.prod: 'https://shivkrupaemporium.in/api',
  };

  static String get baseUrl => _baseUrls[currentEnv]!;
}
