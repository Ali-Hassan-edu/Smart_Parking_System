enum AppEnvironment { development, demonstration, production }

extension AppEnvironmentLabel on AppEnvironment {
  String get label => switch (this) {
    AppEnvironment.development => 'development',
    AppEnvironment.demonstration => 'demonstration',
    AppEnvironment.production => 'production',
  };

  bool get isDevelopment => this == AppEnvironment.development;
}
