import 'dart:convert';
import 'dart:io';
import 'dart:math';

/// Generate fresh local-only credentials without replacing existing ones.
void main() {
  final file = File('torchtogether_server/config/passwords.yaml');
  if (!file.parent.existsSync()) {
    throw StateError('Run from the repository root.');
  }
  if (file.existsSync()) {
    stdout.writeln('Keeping existing local credentials.');
    return;
  }
  final random = Random.secure();
  final output = StringBuffer();
  for (final mode in ['development', 'test']) {
    output.writeln('$mode:');
    for (final key in [
      'database',
      'redis',
      'serviceSecret',
      'emailSecretHashPepper',
      'jwtHmacSha512PrivateKey',
      'jwtRefreshTokenHashPepper',
    ]) {
      final value = base64Url.encode(
        List.generate(64, (_) => random.nextInt(256)),
      );
      output.writeln('  $key: "$value"');
    }
  }
  file.createSync(exclusive: true);
  file.writeAsStringSync(output.toString());
}
