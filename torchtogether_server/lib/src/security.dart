import 'package:serverpod/serverpod.dart';

bool validWebOrigin(String raw) {
  final uri = Uri.tryParse(raw);
  return uri != null &&
      uri.scheme == 'https' &&
      uri.host.isNotEmpty &&
      !uri.host.contains('*') &&
      !uri.host.endsWith('.invalid') &&
      uri.userInfo.isEmpty &&
      uri.path.isEmpty &&
      !uri.hasQuery &&
      !uri.hasFragment &&
      uri.origin == raw;
}

/// Distinguish a missing Origin (native client) from a browser presenting
/// an opaque, repeated or untrusted origin. Tickets remain mandatory.
bool acceptsOrigin(List<String> trusted, Iterable<String>? values) {
  if (values == null) return true;
  return values.length == 1 &&
      trusted.contains(values.single.trim().toLowerCase());
}

Headers protectedHeaders(Headers headers) => headers.transform((h) {
  h['strict-transport-security'] = ['max-age=86400'];
  h['x-content-type-options'] = ['nosniff'];
  h['referrer-policy'] = ['no-referrer'];
  h['x-frame-options'] = ['DENY'];
  h['content-security-policy'] = [
    "frame-ancestors 'none'; base-uri 'self'; object-src 'none'",
  ];
});

// Serverpod handles OPTIONS before middleware. Set the single cloud web
// origin at construction so preflights and POSTs receive the same policy.
Headers? cloudApiHeaders(String? origin) {
  if (origin == null || origin.contains(',') || !validWebOrigin(origin)) {
    return null;
  }
  return protectedHeaders(
    Headers.build((h) {
      h['access-control-allow-origin'] = [origin];
      h['access-control-allow-methods'] = ['POST'];
    }),
  );
}

void enforceSecurity(Serverpod pod) {
  final config = pod.config;
  final trusted = config.allowedOrigins;
  if (config.runMode == ServerpodRunMode.production ||
      config.runMode == ServerpodRunMode.staging) {
    if (trusted == null || trusted.isEmpty || !trusted.every(validWebOrigin)) {
      throw StateError(
        'Set SERVERPOD_ALLOWED_ORIGINS to the exact trusted HTTPS web origins.',
      );
    }
    if (config.apiServer.publicScheme != 'https' ||
        config.database?.requireSsl != true ||
        config.maxRequestSize > 65536 ||
        config.maxRequestSize <= 0) {
      throw StateError(
        'Require HTTPS, database TLS and a request limit of at most 65536 bytes.',
      );
    }
    pod.webServer.addMiddleware(
      (next) => (request) async {
        final result = await next(request);
        if (result is! Response) return result;
        return result.copyWith(headers: protectedHeaders(result.headers));
      },
      '/',
    );
  }
  if (trusted == null) return;
  pod.server.addMiddleware(
    (next) => (request) async {
      if (!acceptsOrigin(trusted, request.headers[HeaderName.origin])) {
        return Response.forbidden(body: Body.fromString('Origin denied.'));
      }
      return next(request);
    },
  );
}

/// Development credentials never authorize access to deployed checkpoints.
String? expeditionKey(String mode, Map<String, String> env) {
  if (mode == 'development') {
    final key = env['LUMA_LOCAL_KEY'];
    return key != null && key.length >= 32 ? key : null;
  }
  if (mode != 'production') return null;
  final key = env['LUMA_CLOUD_KEY'];
  if (key == null) return null;
  if (!RegExp(r'^[a-f0-9]{64}$').hasMatch(key)) {
    throw StateError('Invalid expedition host key');
  }
  return key;
}
