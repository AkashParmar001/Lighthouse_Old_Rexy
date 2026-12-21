import 'dart:async';

import '../../../lobby/result_page.dart';
import '../host_lobby_screen.dart';

import 'package:material_ui/material_ui.dart';
import 'package:torchtogether_client/torchtogether_client.dart';

import '../../../../core/theme/app_colors.dart';
import 'constants/clue_catalog.dart';
import 'models/clue_view_data.dart';
import 'models/torch_view_data.dart';
import 'widgets/clue_collection_panel.dart';
import 'widgets/clue_layer.dart';
import 'widgets/torch_layer.dart';
import 'widgets/underwater_scene.dart';

class HostExpeditionScreen extends StatefulWidget {
  const HostExpeditionScreen({
    super.key,
    required this.ticket,
    this.players = const [],
  });

  final HostTicket ticket;
  final List<String> players;

  @override
  State<HostExpeditionScreen> createState() => _HostExpeditionScreenState();
}

class _HostExpeditionScreenState extends State<HostExpeditionScreen> {
  late final Client _client;
  StreamSubscription<HostFrame>? _subscription;

  HostFrame? _frame;
  String? _error;

  @override
  void initState() {
    super.initState();

    _client = Client(
      const String.fromEnvironment(
        'API_URL',
        defaultValue: 'http://localhost:8080/',
      ),
    );
    _listenToFrames();
  }

  void _listenToFrames() {
    _subscription = _client.game
        .hostFrames(widget.ticket.roomCode, widget.ticket.hostKey)
        .listen(
          (frame) {
            if (!mounted) return;

            setState(() {
              _frame = frame;
              _error = null;
            });
          },
          onError: (Object error) {
            if (!mounted) return;

            setState(() {
              _error = error.toString();
            });
          },
          onDone: () {
            if (_frame?.score.finished == true) return;
            if (!mounted) return;

            setState(() {
              _error = 'Connection to expedition stream closed.';
            });
          },
        );
  }

  Color _parseTorchColor(String value) {
    try {
      final hex = value.replaceFirst('#', '');
      final parsed = int.parse(hex, radix: 16);

      return Color(hex.length == 6 ? 0xFF000000 | parsed : parsed);
    } catch (_) {
      return AppColors.softAqua;
    }
  }

  List<TorchViewData> _buildTorches() {
    final torches = _frame?.torches ?? [];

    return torches.asMap().entries.map((entry) {
      final torch = entry.value;

      return TorchViewData(
        playerId: 'torch-${entry.key}',
        normalizedPosition: Offset(torch.x, torch.y),
        tintColor: _parseTorchColor(torch.color),
        isActive: true,
      );
    }).toList();
  }

  List<ClueViewData> _buildVisibleClues() {
    final visible = _frame?.visibleClues ?? [];

    return visible
        .where(
          (clue) =>
              clue.clueId >= 0 &&
              clue.clueId < ClueCatalog.defaultRelics.length,
        )
        .map((clue) {
          final relic = ClueCatalog.defaultRelics[clue.clueId];

          return ClueViewData(
            id: relic.id,
            title: relic.title,
            imageAssetPath: relic.imageAssetPath,
            sizeFactor: relic.sizeFactor,
            normalizedPosition: Offset(clue.x, clue.y),
            state: clue.state == 'found'
                ? CluePresentationState.discovered
                : CluePresentationState.undiscovered,
          );
        })
        .toList();
  }

  List<ClueViewData> _buildCollectionClues() {
    final foundIds = (_frame?.visibleClues ?? [])
        .where((clue) => clue.state == 'found')
        .where(
          (clue) =>
              clue.clueId >= 0 &&
              clue.clueId < ClueCatalog.defaultRelics.length,
        )
        .map((clue) => ClueCatalog.defaultRelics[clue.clueId].id)
        .toSet();

    return ClueCatalog.defaultRelics.map((relic) {
      return ClueViewData(
        id: relic.id,
        title: relic.title,
        imageAssetPath: relic.imageAssetPath,
        sizeFactor: relic.sizeFactor,
        normalizedPosition: relic.normalizedPosition,
        state: foundIds.contains(relic.id)
            ? CluePresentationState.discovered
            : CluePresentationState.undiscovered,
      );
    }).toList();
  }

  @override
  void dispose() {
    _subscription?.cancel();
    _client.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final frame = _frame;
    if (frame != null && frame.score.finished) {
      final score = frame.score;
      final elapsed = score.durationMs ~/ 1000;
      String digits(int n) => n.toString().padLeft(2, '0');
      void newLobby() {
        Navigator.of(context).pushReplacement(
          MaterialPageRoute(builder: (_) => const HostLobbyScreen()),
        );
      }

      return ResultPage(
        roomCode: widget.ticket.roomCode,
        players: widget.players,
        totalTime: '${digits(elapsed ~/ 60)}:${digits(elapsed % 60)}',
        cluesDiscovered: score.cluesFound,
        totalClues: score.totalClues,
        isVictory: score.won,
        teamStatus: score.won ? 'VICTORY' : 'TIME UP',
        onPlayAgain: newLobby,
        onReturnToLobby: newLobby,
      );
    }
    final seconds = frame == null ? 90 : (frame.timeLeftMs + 999) ~/ 1000;

    return Scaffold(
      backgroundColor: AppColors.deepOcean,
      body: Stack(
        children: [
          Center(
            child: UnderwaterScene(
              torchLayer: TorchLayer(torches: _buildTorches()),
              clueLayer: ClueLayer(clues: _buildVisibleClues()),
              hudLayer: ClueCollectionPanel(clues: _buildCollectionClues()),
            ),
          ),
          Positioned(
            top: 20,
            right: 24,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 14),
              decoration: BoxDecoration(
                color: AppColors.darkTeal.withValues(alpha: 0.9),
                border: Border.all(color: AppColors.glassBorder),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    'TIME  ${seconds}s',
                    style: const TextStyle(
                      color: AppColors.warmIvory,
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'SCORE  ${frame?.score.points ?? 0}',
                    style: const TextStyle(
                      color: AppColors.mutedGold,
                      fontSize: 16,
                    ),
                  ),
                  Text(
                    'CLUES  ${frame?.score.cluesFound ?? 0}/'
                    '${frame?.score.totalClues ?? 5}',
                    style: const TextStyle(
                      color: AppColors.softAqua,
                      fontSize: 14,
                    ),
                  ),
                ],
              ),
            ),
          ),
          if (_error != null)
            Positioned(
              bottom: 20,
              left: 20,
              right: 20,
              child: Text(
                _error!,
                textAlign: TextAlign.center,
                style: const TextStyle(color: Colors.redAccent),
              ),
            ),
        ],
      ),
    );
  }
}
