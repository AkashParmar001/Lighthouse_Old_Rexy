import 'package:flutter_test/flutter_test.dart';

import 'package:client/features/host/host_lobby_screen.dart';

import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets('Host lobby screen can be created', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: HostLobbyScreen(),
      ),
    );
  });
}