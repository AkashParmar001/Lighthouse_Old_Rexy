
import 'package:material_ui/material_ui.dart';

import '../models/clue_view_data.dart';

/// Five clues used in the Torch Together expedition.
abstract final class ClueCatalog {
  static const List<ClueViewData> defaultRelics = [
    ClueViewData(
      id: 'ancient_statue',
      title: 'Ancient Statue',
      imageAssetPath: 'assets/images/clues/ancient_statue.png',
      normalizedPosition: Offset(0.25, 0.21),
      sizeFactor: 0.068,
    ),
    ClueViewData(
      id: 'ancient_books',
      title: 'Ancient Books',
      imageAssetPath: 'assets/images/clues/ancient_books.png',
      normalizedPosition: Offset(0.86, 0.34),
      sizeFactor: 0.065,
    ),
    ClueViewData(
      id: 'magnifying_glass',
      title: 'Magnifying Glass',
      imageAssetPath: 'assets/images/clues/magnifying_glass.png',
      normalizedPosition: Offset(0.22, 0.52),
      sizeFactor: 0.058,
    ),
    ClueViewData(
      id: 'antique_globe',
      title: 'Antique Globe',
      imageAssetPath: 'assets/images/clues/antique_globe.png',
      normalizedPosition: Offset(0.95, 0.75),
      sizeFactor: 0.065,
    ),
    ClueViewData(
      id: 'treasure_chest',
      title: 'Treasure Chest',
      imageAssetPath: 'assets/images/clues/treasure_chest.png',
      normalizedPosition: Offset(0.63, 0.94),
      sizeFactor: 0.070,
    ),
  ];
}
