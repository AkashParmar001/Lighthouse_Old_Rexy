import 'package:client/features/host/expedition/constants/clue_catalog.dart';
import 'package:client/features/host/expedition/models/clue_view_data.dart';
import 'package:client/features/host/expedition/models/torch_view_data.dart';
import 'package:client/features/host/expedition/widgets/clue_collection_panel.dart';
import 'package:client/features/host/expedition/widgets/clue_layer.dart';
import 'package:client/features/host/expedition/widgets/clue_visual.dart';
import 'package:client/features/host/expedition/widgets/torch_layer.dart';
import 'package:client/features/host/expedition/widgets/underwater_scene.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  test('ClueCatalog defines 7 valid PNG relics clear of the left panel', () {
    expect(ClueCatalog.defaultRelics.length, 7);
    for (final clue in ClueCatalog.defaultRelics) {
      expect(clue.imageAssetPath, endsWith('.png'));
      expect(clue.normalizedPosition.dx, greaterThanOrEqualTo(0.22));
      expect(clue.normalizedPosition.dy, inInclusiveRange(0.18, 0.96));
    }
  });

  testWidgets(
    'ClueLayer omits hidden clues and fades out newly discovered clues',
    (WidgetTester tester) async {
      final initialClues = [
        ClueCatalog.defaultRelics[0],
        ClueCatalog.defaultRelics[1].copyWith(
          state: CluePresentationState.hidden,
        ),
      ];

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: SizedBox(
              width: 960,
              height: 540,
              child: ClueLayer(clues: initialClues),
            ),
          ),
        ),
      );

      // Only the undiscovered clue mounts; hidden clue is omitted.
      expect(find.byType(ClueVisual), findsOneWidget);

      // Confirm discovery of first clue -> smoothly disappears from world.
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: SizedBox(
              width: 960,
              height: 540,
              child: ClueLayer(
                clues: [
                  initialClues[0].copyWith(
                    state: CluePresentationState.discovered,
                  ),
                  initialClues[1],
                ],
              ),
            ),
          ),
        ),
      );

      await tester.pumpAndSettle();
      expect(
        find.descendant(
          of: find.byType(ClueVisual),
          matching: find.byType(FadeTransition),
        ),
        findsNothing,
      );
    },
  );

  testWidgets(
    'ClueCollectionPanel displays 7 royal parchment rows and strikes through discovered clues',
    (WidgetTester tester) async {
      final clues = [
        ClueCatalog.defaultRelics[0].copyWith(
          state: CluePresentationState.discovered,
        ),
        ...ClueCatalog.defaultRelics.skip(1),
      ];

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: SizedBox(
              width: 1280,
              height: 720,
              child: ClueCollectionPanel(clues: clues),
            ),
          ),
        ),
      );

      expect(find.text('THE ANCIENT RELICS'), findsOneWidget);
      expect(find.text('TEMPLE DISCOVERY RECORD'), findsOneWidget);
      for (var i = 1; i <= 7; i++) {
        expect(find.text(i.toString().padLeft(2, '0')), findsOneWidget);
      }
      expect(find.text('Ancient Statue'), findsOneWidget);
      expect(find.text('Treasure Chest'), findsOneWidget);

      // No thumbnails or images in the left-side panel.
      expect(find.byType(Image), findsNothing);

      // Discovered clue has strikethrough.
      final discoveredText = tester.widget<AnimatedDefaultTextStyle>(
        find.descendant(
          of: find.byKey(ValueKey<String>(clues[0].id)),
          matching: find.byType(AnimatedDefaultTextStyle),
        ),
      );
      expect(discoveredText.style.decoration, TextDecoration.lineThrough);

      // Undiscovered clue has no strikethrough.
      final undiscoveredText = tester.widget<AnimatedDefaultTextStyle>(
        find.descendant(
          of: find.byKey(ValueKey<String>(clues[1].id)),
          matching: find.byType(AnimatedDefaultTextStyle),
        ),
      );
      expect(undiscoveredText.style.decoration, TextDecoration.none);
    },
  );

  testWidgets(
    'UnderwaterScene integrates ClueLayer beneath TorchLayer with ClueCollectionPanel',
    (WidgetTester tester) async {
      final clues = ClueCatalog.defaultRelics;

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: SizedBox(
              width: 1280,
              height: 720,
              child: UnderwaterScene(
                clueLayer: ClueLayer(clues: clues),
                torchLayer: const TorchLayer(
                  torches: [
                    TorchViewData(
                      playerId: 'p1',
                      normalizedPosition: Offset(0.46, 0.52),
                    ),
                  ],
                ),
                hudLayer: ClueCollectionPanel(clues: clues),
              ),
            ),
          ),
        ),
      );

      expect(find.byType(ClueCollectionPanel), findsOneWidget);
      expect(find.byType(ClueLayer), findsOneWidget);
      expect(find.byType(TorchLayer), findsOneWidget);
      expect(find.text('Treasure Chest'), findsOneWidget);
    },
  );
}
