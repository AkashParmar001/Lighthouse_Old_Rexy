String get gameApi => const bool.fromEnvironment('LAN')
    ? '${Uri.base.origin}/'
    : const String.fromEnvironment(
        'API_URL',
        defaultValue: 'http://localhost:8080/',
      );
