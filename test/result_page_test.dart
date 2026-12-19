import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:material_ui/material_ui.dart';
import 'package:torch_lobby_demo/result_page.dart';

void main() {
  setUpAll(() {
    GoogleFonts.config.allowRuntimeFetching = false;
  });

  Future<void> pumpAtSize(
    WidgetTester tester,
    Size size, {
    required ResultPage page,
  }) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(MaterialApp(home: page));
    await tester.pumpAndSettle();
  }

  final sizes = <String, Size>{
    'desktop wide': const Size(1440, 900),
    'laptop standard': const Size(1280, 720),
    'laptop short': const Size(1024, 600),
    'compact browser': const Size(800, 720),
    'narrow browser': const Size(540, 800),
    'small mobile': const Size(360, 780),
  };

  for (final entry in sizes.entries) {
    testWidgets('renders preview without overflow on ${entry.key}', (
      tester,
    ) async {
      await pumpAtSize(
        tester,
        entry.value,
        page: ResultPage.preview(
          onPlayAgain: () {},
          onReturnToLobby: () {},
        ),
      );

      expect(find.text('EXPEDITION COMPLETE'), findsOneWidget);
      expect(find.text('Well Done, Explorers!'), findsOneWidget);
      expect(find.text('7 / 10'), findsOneWidget);
      expect(find.text('PLAY AGAIN'), findsOneWidget);
      expect(find.text('RETURN TO LOBBY'), findsOneWidget);
      expect(find.text('CaptainNova'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('never displays fake sample data by default', (tester) async {
    await pumpAtSize(
      tester,
      const Size(1280, 720),
      page: const ResultPage(),
    );

    expect(find.text('CaptainNova'), findsNothing);
    expect(find.text('18:42'), findsNothing);
    expect(find.text('--:--'), findsOneWidget);
    expect(find.text('0 / 10'), findsOneWidget);
    expect(
      find.text('No explorers recorded for this expedition.'),
      findsOneWidget,
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('renders 2-player and 12-player dynamic rosters cleanly', (
    tester,
  ) async {
    await pumpAtSize(
      tester,
      const Size(1280, 720),
      page: ResultPage(
        roomCode: 'CORAL-02',
        totalTime: '12:08',
        cluesDiscovered: 8,
        players: const ['Marina', 'Kai'],
        teamStatus: 'VICTORY',
        onPlayAgain: () {},
      ),
    );
    expect(find.text('2'), findsOneWidget);
    expect(find.text('Marina'), findsOneWidget);
    expect(find.text('Kai'), findsOneWidget);
    expect(tester.takeException(), isNull);

    final twelvePlayers = List.generate(12, (i) => 'Explorer_${i + 1}');
    await pumpAtSize(
      tester,
      const Size(1440, 900),
      page: ResultPage(
        roomCode: 'ABYSS-12',
        totalTime: '29:54',
        cluesDiscovered: 10,
        players: twelvePlayers,
        teamStatus: 'VICTORY',
        onPlayAgain: () {},
      ),
    );
    expect(find.text('12'), findsOneWidget);
    expect(find.text('Explorer_1'), findsOneWidget);
    expect(find.text('Explorer_12'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('displays clue counts from 0/10 through 10/10 accurately', (
    tester,
  ) async {
    for (int count = 0; count <= 10; count++) {
      await pumpAtSize(
        tester,
        const Size(1280, 720),
        page: ResultPage(
          roomCode: 'CLUE-10',
          totalTime: '15:00',
          cluesDiscovered: count,
          players: const ['Ava', 'Leo'],
          teamStatus: count == 10 ? 'VICTORY' : 'UNSUCCESSFUL',
        ),
      );
      expect(find.text('$count / 10'), findsOneWidget);
      expect(tester.takeException(), isNull);
    }
  });

  testWidgets('supports both victory and unsuccessful outcomes', (
    tester,
  ) async {
    await pumpAtSize(
      tester,
      const Size(1280, 720),
      page: const ResultPage(
        roomCode: 'WIN-2026',
        totalTime: '17:30',
        cluesDiscovered: 10,
        players: ['Nora', 'Eli'],
        teamStatus: 'VICTORY',
      ),
    );
    expect(find.text('Well Done, Explorers!'), findsOneWidget);
    expect(find.text('TEAM VICTORY'), findsOneWidget);
    expect(
      find.text('Together, you uncovered every secret of the lost city.'),
      findsOneWidget,
    );

    await pumpAtSize(
      tester,
      const Size(1280, 720),
      page: const ResultPage(
        roomCode: 'FAIL-2026',
        totalTime: '30:00',
        cluesDiscovered: 4,
        players: ['Nora', 'Eli'],
        teamStatus: 'UNSUCCESSFUL',
      ),
    );
    expect(find.text('So Close, Explorers!'), findsOneWidget);
    expect(find.text('TEAM UNSUCCESSFUL'), findsOneWidget);
    expect(
      find.text(
        'You discovered 4 of 10 clues. Rally your team and try again.',
      ),
      findsOneWidget,
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'buttons work on 1280x720 with async loading, duplicate guard, and errors',
    (tester) async {
      var calls = 0;
      var returnTapped = false;
      final completer = Completer<void>();

      await pumpAtSize(
        tester,
        const Size(1280, 720),
        page: ResultPage.preview(
          onPlayAgainAsync: () {
            calls++;
            return completer.future;
          },
          onReturnToLobby: () => returnTapped = true,
        ),
      );

      // First tap enters loading state.
      await tester.tap(find.text('PLAY AGAIN'));
      await tester.pump();
      expect(calls, 1);
      expect(find.text('STARTING...'), findsOneWidget);

      // Tapping again while loading does not trigger duplicate requests.
      await tester.tap(find.text('STARTING...'), warnIfMissed: false);
      await tester.pump();
      expect(calls, 1);

      // Fail request and verify error banner appears cleanly.
      completer.completeError(Exception('Connection lost. Please retry.'));
      await tester.pumpAndSettle();
      expect(find.text('Connection lost. Please retry.'), findsOneWidget);
      expect(find.text('PLAY AGAIN'), findsOneWidget);

      // Return to Lobby works once loading completes.
      await tester.tap(find.text('RETURN TO LOBBY'));
      await tester.pump();
      expect(returnTapped, isTrue);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('supports successful async play again flow', (tester) async {
    var restarted = false;

    await pumpAtSize(
      tester,
      const Size(1280, 720),
      page: ResultPage.preview(
        onPlayAgainAsync: () async {
          restarted = true;
        },
      ),
    );

    await tester.tap(find.text('PLAY AGAIN'));
    await tester.pumpAndSettle();
    expect(restarted, isTrue);
    expect(tester.takeException(), isNull);
  });
}
