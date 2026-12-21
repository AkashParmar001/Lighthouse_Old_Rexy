import 'package:torchtogether_client/torchtogether_client.dart' show RoundScore;

import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:material_ui/material_ui.dart';
import 'package:client/lobby/result_page.dart';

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
          cluesDiscovered: 5,
          totalClues: 5,
          onPlayAgain: () {},
          onReturnToLobby: () {},
        ),
      );

      expect(find.text('EXPEDITION COMPLETE'), findsOneWidget);
      expect(find.text('Well Done, Explorers!'), findsOneWidget);
      expect(find.text('5 / 5'), findsOneWidget);
      expect(find.text('PLAY AGAIN'), findsOneWidget);
      expect(find.text('RETURN TO LOBBY'), findsOneWidget);
      expect(find.text('CaptainNova'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('never displays fake sample data by default', (tester) async {
    await pumpAtSize(tester, const Size(1280, 720), page: const ResultPage());

    expect(find.text('CaptainNova'), findsNothing);
    expect(find.text('18:42'), findsNothing);
    expect(find.text('--:--'), findsOneWidget);
    expect(find.text('0 / 5'), findsOneWidget);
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
        cluesDiscovered: 5,
        totalClues: 5,
        players: const ['Marina', 'Kai'],
        teamStatus: 'VICTORY',
        isVictory: true,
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
        cluesDiscovered: 5,
        totalClues: 5,
        players: twelvePlayers,
        teamStatus: 'VICTORY',
        isVictory: true,
        onPlayAgain: () {},
      ),
    );

    expect(find.text('12'), findsOneWidget);
    expect(find.text('Explorer_1'), findsOneWidget);
    expect(find.text('Explorer_12'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('displays clue counts from 0/5 through 5/5 accurately', (
    tester,
  ) async {
    for (int count = 0; count <= 5; count++) {
      await pumpAtSize(
        tester,
        const Size(1280, 720),
        page: ResultPage(
          roomCode: 'CLUE-05',
          totalTime: '15:00',
          cluesDiscovered: count,
          totalClues: 5,
          players: const ['Ava', 'Leo'],
          teamStatus: count == 5 ? 'VICTORY' : 'TIMEOUT',
          isVictory: count == 5,
        ),
      );

      expect(find.text('$count / 5'), findsOneWidget);
      expect(tester.takeException(), isNull);
    }
  });

  testWidgets('supports victory and partial timeout outcomes', (tester) async {
    // Full victory: all five clues discovered.
    await pumpAtSize(
      tester,
      const Size(1280, 720),
      page: const ResultPage(
        roomCode: 'WIN-2026',
        totalTime: '17:30',
        cluesDiscovered: 5,
        totalClues: 5,
        players: ['Nora', 'Eli'],
        teamStatus: 'VICTORY',
        isVictory: true,
      ),
    );

    expect(find.text('Well Done, Explorers!'), findsOneWidget);
    expect(find.text('TEAM VICTORY'), findsOneWidget);
    expect(find.text('5 / 5'), findsOneWidget);
    expect(find.text('17:30'), findsOneWidget);
    expect(find.text('Nora'), findsOneWidget);
    expect(find.text('Eli'), findsOneWidget);
    expect(
      find.text('Together, you uncovered every secret of the lost city.'),
      findsOneWidget,
    );

    // Timeout: only three of five clues discovered.
    await pumpAtSize(
      tester,
      const Size(1280, 720),
      page: const ResultPage(
        roomCode: 'FAIL-2026',
        totalTime: '30:00',
        cluesDiscovered: 3,
        totalClues: 5,
        players: ['Nora', 'Eli'],
        teamStatus: 'TIMEOUT',
        isVictory: false,
      ),
    );

    expect(find.text('So Close, Explorers!'), findsOneWidget);
    expect(find.text('EXPEDITION ENDED'), findsOneWidget);
    expect(find.text('3 / 5'), findsOneWidget);
    expect(find.text('30:00'), findsOneWidget);
    expect(find.text('Nora'), findsOneWidget);
    expect(find.text('Eli'), findsOneWidget);
    expect(
      find.text('You discovered 3 of 5 clues. Rally your team and try again.'),
      findsOneWidget,
    );

    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'buttons support async loading, duplicate guard, errors and lobby return',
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

      await tester.tap(find.text('PLAY AGAIN'));
      await tester.pump();

      expect(calls, 1);
      expect(find.text('STARTING...'), findsOneWidget);

      // A second tap must not create another request.
      await tester.tap(find.text('STARTING...'), warnIfMissed: false);
      await tester.pump();

      expect(calls, 1);

      completer.completeError(Exception('Connection lost. Please retry.'));
      await tester.pumpAndSettle();

      expect(find.text('Connection lost. Please retry.'), findsOneWidget);
      expect(find.text('PLAY AGAIN'), findsOneWidget);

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

  for (final win in [true, false]) {
    testWidgets('server result and new lobby, won=$win', (tester) async {
      var calls = 0;
      final ready = Completer<void>();
      final page = ResultPage.fromScore(
        roomCode: 'ABCD23',
        players: const ['Nora', 'Eli'],
        score: RoundScore(
          cluesFound: win ? 5 : 3,
          totalClues: 5,
          points: win ? 500 : 300,
          durationMs: win ? 13500 : 90000,
          finished: true,
          won: win,
        ),
        openLobby: () {
          calls++;
          return ready.future;
        },
      );
      await pumpAtSize(tester, const Size(1280, 720), page: page);
      for (final label in [
        'Nora',
        'Eli',
        win ? '5 / 5' : '3 / 5',
        win ? '00:13' : '01:30',
        win ? 'TEAM VICTORY' : 'EXPEDITION ENDED',
      ]) {
        expect(find.text(label), findsWidgets);
      }
      expect(page.roomCode, 'ABCD23');
      await tester.tap(find.text(win ? 'PLAY AGAIN' : 'RETURN TO LOBBY'));
      await tester.pump();
      await tester.tap(find.text('RETURN TO LOBBY'), warnIfMissed: false);
      expect(calls, 1);
      ready.complete();
      await tester.pumpAndSettle();
    });
  }
}
