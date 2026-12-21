import 'package:client/join.dart';
import 'package:client/lobby/main.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:material_ui/material_ui.dart';
import 'package:qr_flutter/qr_flutter.dart';

void main() {
  testWidgets(
    'Host uses the live room and five explorers instead of preview data',
    (tester) async {
      GoogleFonts.config.allowRuntimeFetching = false;
      tester.view.physicalSize = const Size(1280, 800);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      var started = false;
      const link = 'http://example.test/?join=ABC234';
      await tester.pumpWidget(
        MaterialApp(
          home: HostLobby(
            code: 'ABC234',
            players: const ['Amber', 'Blue', 'Coral', 'Reef', 'Wave'],
            joinUrl: link,
            start: () {
              started = true;
            },
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('ABC234'), findsOneWidget);
      expect(find.text('Amber'), findsOneWidget);
      expect(find.text('CaptainNova'), findsNothing);
      expect(find.byType(QrImageView), findsOneWidget);
      expect(find.text(link), findsOneWidget);
      await tester.tap(find.text('START EXPEDITION'));
      expect(started, isTrue);
    },
  );
  testWidgets('Phone preloads QR room and rejects an empty name', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(360, 740);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(const MaterialApp(home: JoinPage(code: 'ABC234')));
    await tester.pumpAndSettle();
    expect(find.text('ABC234'), findsOneWidget);
    await tester.tap(find.byType(FilledButton));
    await tester.pump();
    expect(find.textContaining('your name'), findsOneWidget);
  });
}
