import '../../lobby/main.dart' show HostLobby;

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
    final ticket = _ticket;
    if (ticket == null) {
      return Scaffold(
        backgroundColor: AppColors.deepOcean,
        body: Center(
          child: _loading
              ? const CircularProgressIndicator()
              : FilledButton(
                  onPressed: () {
                    setState(() => _loading = true);
                    _createRoom();
                  },
                  child: const Text('Retry room creation'),
                ),
        ),
      );
    }
    final link = Uri.base.resolve('/?join=${ticket.roomCode}').toString();
    final lobby = HostLobby(
      code: ticket.roomCode,
      players: _players,
      joinUrl: link,
      start: _starting || _players.length < 2 ? null : _startExpedition,
      status: _starting
          ? 'Starting…'
          : _error != null
          ? 'Room unavailable. Refresh to open a new lobby.'
          : _players.length >= 2
          ? 'Ready to start'
          : null,
    );
    return LayoutBuilder(
      builder: (_, box) => box.maxWidth < 950 || box.maxHeight < 750
          ? ColoredBox(
              color: AppColors.deepOcean,
              child: FittedBox(
                child: SizedBox(width: 1280, height: 800, child: lobby),
              ),
            )
          : lobby,
    );
  }
}
