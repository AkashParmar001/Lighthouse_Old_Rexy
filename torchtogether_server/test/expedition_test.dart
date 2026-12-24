import 'dart:convert';
import 'dart:io';
import 'package:test/test.dart';
import 'package:torchtogether_server/src/generated/serverpod.dart';
import 'package:torchtogether_server/src/web/routes/expedition_route.dart';

void main() {
  test('reject malformed state and gate the alternate ending', () {
    expect(expeditionOptions('-----------'), 0);
    expect(expeditionOptions('00--0------'), 0);
    expect(expeditionOptions('000000-----'), 0);
    expect(expeditionOptions('00000000000'), 3);
    expect(expeditionOptions('10000100000'), 2);
    expect(expeditionOptions('11000000000'), 2);
    expect(expeditionOptions('00000100000'), 3);
    expect(expeditionOptions('0000000000x'), -1);
    expect(expeditionOptions('000000'), -1);
    expect(expeditionOptions('000'), -1);
  });
  test('Serverpod serves the expedition contract over HTTP', () async {
    final local = ServerConfig(
      port: 0,
      publicScheme: 'http',
      publicHost: 'localhost',
      publicPort: 0,
    );
    final pod = Serverpod(
      [],
      config: ServerpodConfig(apiServer: local, webServer: local),
    );
    pod.webServer.addRoute(ExpeditionRoute(), '/expedition/v1/endings');
    await pod.start();
    addTearDown(() async {
      // Stop this fixture without terminating other tests in the same VM.
      await pod.shutdown(exitProcess: false);
    });
    final client = HttpClient();
    addTearDown(() => client.close(force: true));
    final port = pod.config.webServer!.port;
    final request = await client.getUrl(
      Uri.parse(
        'http://localhost:$port/expedition/v1/endings?state=00000000000',
      ),
    );
    final response = await request.close();
    expect(response.statusCode, 200);
    expect(jsonDecode(await response.transform(utf8.decoder).join()), {
      'state': '00000000000',
      'version': 1,
      'options': 3,
    });
    if (Platform.environment['RUN_EXPEDITION'] == '1') {
      final run = await Process.run(
        'node',
        ['tools/smoke.mjs'],
        workingDirectory: '../expedition',
        environment: {'EXPEDITION_SERVERPOD': 'http://localhost:$port'},
      );
      expect(run.exitCode, 0, reason: '${run.stdout} ${run.stderr}');
    }
  }, timeout: Timeout(Duration(seconds: 60)));
}
