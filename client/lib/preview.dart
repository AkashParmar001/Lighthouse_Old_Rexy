import 'package:material_ui/material_ui.dart';

import 'features/host/expedition/demo/demo_clue_preview.dart';

void main() {
  runApp(
    const MaterialApp(
      debugShowCheckedModeBanner: false,
      home: Scaffold(body: DemoCluePreview()),
    ),
  );
}
