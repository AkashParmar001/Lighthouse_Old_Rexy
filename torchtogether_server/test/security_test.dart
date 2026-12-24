import 'package:test/test.dart';
import 'package:torchtogether_server/src/security.dart';

void main() {
  test('cloud API pins the web origin and protects responses', () {
    const origin = 'https://game.example.org';
    final headers = cloudApiHeaders(origin)!;
    expect(headers['access-control-allow-origin'], [origin]);
    expect(headers['access-control-allow-methods'], ['POST']);
    expect(headers['strict-transport-security'], ['max-age=86400']);
    expect(headers['x-content-type-options'], ['nosniff']);
    expect(headers['x-frame-options'], ['DENY']);
    expect(
      headers['content-security-policy']!.single,
      contains("frame-ancestors 'none'"),
    );
    expect(cloudApiHeaders(null), isNull);
    expect(cloudApiHeaders('*'), isNull);
    expect(cloudApiHeaders('http://game.example.org'), isNull);
  });
  test('cloud stream requires an independent production key', () {
    final key = 'ab' * 32;
    expect(expeditionKey('production', {'LUMA_LOCAL_KEY': key}), isNull);
    expect(expeditionKey('development', {'LUMA_CLOUD_KEY': key}), isNull);
    expect(expeditionKey('production', {'LUMA_CLOUD_KEY': key}), key);
    expect(
      () => expeditionKey('production', {'LUMA_CLOUD_KEY': 'short'}),
      throwsStateError,
    );
  });
  test('only explicit HTTPS origins are allowed for deployment', () {
    expect(validWebOrigin('https://game.example.org'), isTrue);
    expect(validWebOrigin('https://game.example.org:8443'), isTrue);
    for (final bad in [
      'http://game.example.org',
      '*',
      'https://*.example.org',
      'https://unconfigured.invalid',
      'https://example.org/path',
      'https://user@example.org',
      'https://example.org?x=1',
      'null',
    ]) {
      expect(validWebOrigin(bad), isFalse, reason: bad);
    }
  });
  test('reject opaque, repeated and deceptive browser origins', () {
    const trusted = ['https://game.example.org'];
    expect(acceptsOrigin(trusted, null), isTrue);
    expect(acceptsOrigin(trusted, ['https://GAME.example.org']), isTrue);
    for (final bad in [
      ['null'],
      ['https://game.example.org.bad'],
      [...trusted, ...trusted],
      ['https://game.example.org:80'],
    ]) {
      expect(acceptsOrigin(trusted, bad), isFalse);
    }
  });
}
