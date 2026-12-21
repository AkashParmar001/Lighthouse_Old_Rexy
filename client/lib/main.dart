import 'package:material_ui/material_ui.dart';

import 'features/host/host_lobby_screen.dart';
import 'join.dart';

void main() {
  final code = Uri.base.queryParameters['join'];
  runApp(
    MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Torch Together',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xff18c895),
          brightness: Brightness.dark,
        ),
        scaffoldBackgroundColor: const Color(0xff031a20),
      ),
      home: code == null ? const HostLobbyScreen() : JoinPage(code: code),
    ),
  );
}
