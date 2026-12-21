import 'package:material_ui/material_ui.dart';

import 'result_page.dart';

void main() => runApp(const ResultPreviewApp());

/// Temporary entry point for previewing [ResultPage] in isolation.
class ResultPreviewApp extends StatelessWidget {
  const ResultPreviewApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Torch Together — Result Preview',
      theme: ThemeData(
        brightness: Brightness.dark,
        scaffoldBackgroundColor: const Color(0xFF031A20),
        useMaterial3: true,
      ),
      // Note: ResultPage.preview() is a factory constructor (not const).
      home: ResultPage.preview(),
    );
  }
}
