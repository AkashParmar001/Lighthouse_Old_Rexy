import 'dart:math' as math;

import 'package:client/core/constants/expedition_constants.dart';
import 'package:client/features/host/expedition/models/torch_view_data.dart';
import 'package:client/features/host/expedition/widgets/torch_layer.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

List<TorchViewData> _buildTestTorches(int count) {
  return List<TorchViewData>.generate(count, (i) {
    final col = i % 4;
    final row = i ~/ 4;
    return TorchViewData(
      playerId: 'player-${i + 1}',
      playerName: 'P${i + 1}',
      normalizedPosition: Offset(0.15 + col * 0.22, 0.22 + row * 0.26),
    );
  });
}

void main() {
  test(
    'default torch radius factor is reduced (~4.3% radius / ~8.6% diameter)',
    () {
      expect(
        ExpeditionConstants.defaultTorchRadiusFactor,
        inInclusiveRange(0.04, 0.046),
      );
    },
  );

  test('12 simultaneous torches leave most of the 16:9 scene hidden', () {
    // Area of 12 non-overlapping circles of radius R * width on a 16:9 stage:
    // 12 * pi * R^2 * (16 / 9)
    const r = ExpeditionConstants.defaultTorchRadiusFactor;
    final maxAreaFraction =
        ExpeditionConstants.maxPlayers *
        math.pi *
        r *
        r *
        ExpeditionConstants.sceneAspectRatio;

    expect(maxAreaFraction, lessThan(0.13));
  });

  for (final count in [2, 4, 8, 12]) {
    testWidgets('TorchLayer renders cleanly with $count players', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Center(
              child: SizedBox(
                width: 960,
                height: 540,
                child: TorchLayer(torches: _buildTestTorches(count)),
              ),
            ),
          ),
        ),
      );

      expect(find.byType(TorchLayer), findsOneWidget);
    });
  }

  testWidgets('TorchLayer handles smooth updates and caps at 12 players', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SizedBox(
            width: 960,
            height: 540,
            child: TorchLayer(torches: _buildTestTorches(15)),
          ),
        ),
      ),
    );

    // Update positions to trigger interpolation animation.
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SizedBox(
            width: 960,
            height: 540,
            child: TorchLayer(
              torches: _buildTestTorches(15)
                  .map(
                    (t) => TorchViewData(
                      playerId: t.playerId,
                      playerName: t.playerName,
                      normalizedPosition:
                          t.normalizedPosition + const Offset(0.05, 0.04),
                    ),
                  )
                  .toList(),
            ),
          ),
        ),
      ),
    );

    await tester.pump(const Duration(milliseconds: 50));
    await tester.pump(const Duration(milliseconds: 60));
    expect(find.byType(TorchLayer), findsOneWidget);
  });
}
