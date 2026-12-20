import 'package:material_ui/material_ui.dart';

import 'features/host/host_lobby_screen.dart';

void main() {
  runApp(
    const MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Torch Together',
      home: HostLobbyScreen(),
    ),
  );
}