import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:torchtogether_client/torchtogether_client.dart';

import '../../../core/theme/app_colors.dart';
import 'expedition/host_expedition_screen.dart';

class HostLobbyScreen extends StatefulWidget {
  const HostLobbyScreen({super.key, this.initialTicket});
  final HostTicket? initialTicket;

  @override
  State<HostLobbyScreen> createState() => _HostLobbyScreenState();
}

class _HostLobbyScreenState extends State<HostLobbyScreen> {
  late final Client _client;

  HostTicket? _ticket;
  List<String> _players = [];
  Timer? _rosterTimer;

  bool _loading = true;
  bool _starting = false;
  bool _refreshing = false;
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
    _createRoom();
  }

  Future<void> _createRoom() async {
    try {
      final ticket = widget.initialTicket ?? await _client.room.create();

      if (!mounted) return;

      setState(() {
        _ticket = ticket;
        _loading = false;
      });

      await _refreshRoster();

      if (!mounted || _starting) return;
      _rosterTimer = Timer.periodic(
        const Duration(seconds: 2),
        (_) => _refreshRoster(),
      );
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _error = e.toString();
      });
    }
  }

  Future<void> _refreshRoster() async {
    final ticket = _ticket;
    if (ticket == null || !mounted || _starting || _refreshing) return;
    _refreshing = true;

    try {
      final players = await _client.room.roster(
        ticket.roomCode,
        ticket.hostKey,
      );

      if (!mounted) return;

      setState(() {
        _players = players;
        _error = null;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = e.toString();
      });
    } finally {
      _refreshing = false;
    }
  }

  Future<void> _startExpedition() async {
    final ticket = _ticket;

    if (ticket == null || _players.length < 2 || _starting) {
      return;
    }

    setState(() {
      _starting = true;
      _error = null;
    });

    try {
      await _client.room.start(ticket.roomCode, ticket.hostKey);

      if (!mounted) return;

      _rosterTimer?.cancel();

      Navigator.of(context).pushReplacement(
        MaterialPageRoute(
          builder: (_) => HostExpeditionScreen(
            ticket: ticket,
            players: List.unmodifiable(_players),
          ),
        ),
      );
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _starting = false;
        _error = e.toString();
      });
    }
  }

  @override
  void dispose() {
    _rosterTimer?.cancel();
    _client.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.deepOcean,
      body: Center(
        child: _loading
            ? const CircularProgressIndicator(color: AppColors.mutedGold)
            : Padding(
                padding: const EdgeInsets.all(32),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 650),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Text(
                        'TORCH TOGETHER',
                        style: TextStyle(
                          color: AppColors.warmIvory,
                          fontSize: 32,
                          fontWeight: FontWeight.bold,
                          letterSpacing: 4,
                        ),
                      ),
                      const SizedBox(height: 12),
                      const Text(
                        'UNDERWATER EXPEDITION',
                        style: TextStyle(
                          color: AppColors.softAqua,
                          letterSpacing: 3,
                        ),
                      ),
                      const SizedBox(height: 48),
                      const Text(
                        'ROOM CODE',
                        style: TextStyle(
                          color: AppColors.mutedGold,
                          letterSpacing: 3,
                        ),
                      ),
                      const SizedBox(height: 12),
                      Text(
                        _ticket?.roomCode ?? '------',
                        style: const TextStyle(
                          color: AppColors.warmIvory,
                          fontSize: 48,
                          fontWeight: FontWeight.bold,
                          letterSpacing: 12,
                        ),
                      ),
                      const SizedBox(height: 40),
                      Text(
                        'PLAYERS JOINED (${_players.length}/12)',
                        style: const TextStyle(
                          color: AppColors.mutedGold,
                          letterSpacing: 2,
                        ),
                      ),
                      const SizedBox(height: 16),
                      ..._players.asMap().entries.map(
                        (entry) => Padding(
                          padding: const EdgeInsets.symmetric(vertical: 6),
                          child: Text(
                            '${entry.key + 1}. ${entry.value}',
                            style: const TextStyle(
                              color: AppColors.warmIvory,
                              fontSize: 18,
                            ),
                          ),
                        ),
                      ),
                      if (_players.isEmpty)
                        const Text(
                          'Waiting for explorers to join...',
                          style: TextStyle(color: AppColors.softAqua),
                        ),
                      const SizedBox(height: 32),
                      if (_error != null)
                        Text(
                          _error!,
                          textAlign: TextAlign.center,
                          style: const TextStyle(color: Colors.redAccent),
                        ),
                      const SizedBox(height: 16),
                      ElevatedButton(
                        onPressed: _players.length >= 2 && !_starting
                            ? _startExpedition
                            : null,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.mutedGold,
                          foregroundColor: AppColors.deepOcean,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 36,
                            vertical: 18,
                          ),
                        ),
                        child: Text(
                          _starting ? 'STARTING...' : 'START EXPEDITION',
                        ),
                      ),
                      const SizedBox(height: 16),
                      const Text(
                        'At least 2 players are needed to begin.',
                        style: TextStyle(color: AppColors.softAqua),
                      ),
                    ],
                  ),
                ),
              ),
      ),
    );
  }
}
