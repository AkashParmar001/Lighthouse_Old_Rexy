import 'package:client/game_api.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test(
    'Motion host QR uses the paired HTTPS origin and only the room code',
    () {
      final page = Uri.parse('http://192.168.1.20:8793/?other=ignored#old');
      expect(
        playerLink(page, 'ABCD23', lan: true).toString(),
        'https://192.168.1.20:8792/?join=ABCD23',
      );
    },
  );
  test(
    'Ordinary touch and deployed hosts keep their original scheme and port',
    () {
      for (final origin in [
        'http://192.168.1.20:8790',
        'https://example.com',
      ]) {
        expect(
          playerLink(Uri.parse(origin), 'ABCD23', lan: true).toString(),
          '$origin/?join=ABCD23',
        );
      }
    },
  );
}
