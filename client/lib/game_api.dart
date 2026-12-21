String get gameApi => const bool.fromEnvironment('LAN')
    ? '${Uri.base.origin}/'
    : const String.fromEnvironment(
        'API_URL',
        defaultValue: 'http://localhost:8080/',
      );

/// The paired LAN host can display a trusted phone link without requiring
/// the host laptop to install the test certificate.
Uri playerLink(
  Uri page,
  String code, {
  bool lan = const bool.fromEnvironment('LAN'),
}) {
  final link = page.resolve('/').replace(queryParameters: {'join': code});
  if (lan && page.scheme == 'http' && page.port == 8793) {
    return link.replace(scheme: 'https', port: 8792);
  }
  return link;
}
