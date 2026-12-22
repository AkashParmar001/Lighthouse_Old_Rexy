import 'package:serverpod/serverpod.dart';

/// One character per landmark in protocol order. No player or room identifiers.
int expeditionOptions(String state) {
  if (state.length != 6 || !RegExp(r'^[01-]{6}$').hasMatch(state)) {
    return -1;
  }
  if (state.replaceAll('-', '').length < 3) return 0;
  final bridge =
      state[1] == '0' &&
      state[4] == '0' &&
      (state[0] == '0' || state[5] == '0');
  return bridge ? 3 : 2;
}

class ExpeditionRoute extends WidgetRoute {
  @override
  Future<WebWidget> build(Session session, Request request) async {
    final state = request.url.queryParameters['state'] ?? '';
    return JsonWidget(
      object: {
        'version': 1,
        'state': state.length == 6 ? state : '',
        'options': expeditionOptions(state),
      },
    );
  }
}
