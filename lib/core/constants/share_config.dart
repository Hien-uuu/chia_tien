abstract final class ShareConfig {
  ShareConfig._();

  static const int defaultPort = 9847;
  static const Duration sessionTtl = Duration(minutes: 5);
  static const String apiHealth = 'health';
  static const String apiManifest = 'manifest';
  static const String apiBundle = 'bundle';

  static String viewPath(String token, String segment) => '/view/$token/$segment';
}
