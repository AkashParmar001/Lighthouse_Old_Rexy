import 'package:client/game_api.dart';

import 'dart:async';

import '../../../lobby/result_page.dart';
import '../host_lobby_screen.dart';

import 'package:material_ui/material_ui.dart';
import 'package:torchtogether_client/torchtogether_client.dart';

import '../../../../core/theme/app_colors.dart';
import 'constants/clue_catalog.dart';
import 'models/clue_view_data.dart';
import 'models/torch_view_data.dart';

import 'package:client/story.dart';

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

  bool _openingLobby = false;
  HostFrame? _frame;
  final discoveries = <int>{};
  String? _error;

  @override
  void initState() {
    super.initState();

    _client = Client(gameApi);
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
              discoveries.addAll(
                frame.visibleClues
                    .where((c) => c.state == 'found')
                    .map((c) => c.clueId),
              );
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
        playerId: torch.color,
        radiusFactor: .0675,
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

  Future<void> _openLobby() async {
    if (_openingLobby) return;
    _openingLobby = true;
    try {
      final ticket = await _client.room.create();
      if (!mounted) return;
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(
          builder: (_) => HostLobbyScreen(initialTicket: ticket),
        ),
      );
    } catch (_) {
      _openingLobby = false;
      throw Exception('Unable to open the lobby. Please retry.');
    }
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
      return Scaffold(
        body: SafeArea(
          child: Column(
            children: [
              JournalButton(finished: true, found: discoveries),
              Expanded(
                child: ResultPage.fromScore(
                  score: frame.score,
                  roomCode: widget.ticket.roomCode,
                  players: widget.players,
                  openLobby: _openLobby,
                ),
              ),
            ],
          ),
        ),
      );
    }
    final seconds = ((frame?.timeLeftMs ?? 90000) + 999) ~/ 1000;
    final active = frame?.visibleClues
        .where((c) => c.state == 'glimmer')
        .firstOrNull;
    final note = active != null
        ? 'Join the light on the ${relics[active.clueId]} • Hold together for 1 second'
        : discoveries.isEmpty
        ? 'Sweep the canals. Hold two beams on each relic for one second.'
        : signals[discoveries.last];
    return Scaffold(
      backgroundColor: AppColors.deepOcean,
      body: SafeArea(
        child: Column(
          children: [
            SizedBox(
              height: 44,
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  'LUMA    /    THE LOST MINUTE          •          ${seconds}s          •          ${frame?.score.points ?? 0} POINTS          •          ${discoveries.length} / 5',
                  style: const TextStyle(
                    color: gold,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 1.4,
                    fontSize: 18,
                  ),
                ),
              ),
            ),
            Expanded(
              child: UnderwaterScene(
                backgroundAssetPath: atlas,
                torchLayer: TorchLayer(
                  torches: _buildTorches(),
                  darknessOpacity: .69,
                ),
                clueLayer: ClueLayer(clues: _buildVisibleClues()),
              ),
            ),
            SizedBox(
              height: 34,
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  _error ?? note,
                  style: const TextStyle(fontSize: 18, color: Colors.white),
                ),
              ),
            ),
            SizedBox(
              height: 36,
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Row(
                  children: [
                    for (int i = 0; i < 5; i++)
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 12),
                        child: Text(
                          '${discoveries.contains(i) ? "✓" : "○"}  ${relics[i]}',
                          style: TextStyle(
                            fontSize: 16,
                            color: discoveries.contains(i)
                                ? gold
                                : Colors.white60,
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
