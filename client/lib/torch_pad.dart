import 'motion_stub.dart' if (dart.library.js_interop) 'motion_web.dart';

import 'dart:async';

import 'join.dart' show client;

import 'package:material_ui/material_ui.dart';
import 'package:torchtogether_client/torchtogether_client.dart';

class TorchPadScreen extends StatefulWidget {
  const TorchPadScreen({super.key, required this.ticket});
  final JoinTicket ticket;
  @override
  State<TorchPadScreen> createState() => _PadState();
}

class _PadState extends State<TorchPadScreen> {
  JoinTicket get p => widget.ticket;
  StreamController<TorchState>? input;
  Timer? timer;
  TorchState? point;
  bool dirty = false, failed = false;

  bool motion = false, waiting = false;
  String hint = 'Hold the phone face up. Tilt or drag to aim.';
  void touch([String? message]) {
    if (motion || waiting) stopMotion();
    setState(() {
      motion = waiting = false;
      hint = message ?? 'Touch mode • Drag to aim';
    });
  }

  void aim(double x, double y) {
    if (!mounted) return;
    setState(() {
      point = TorchState(color: p.color, x: x, y: y);
      dirty = true;
    });
  }

  void enable() {
    setState(() {
      waiting = true;
      hint = 'Hold still while the torch centers…';
    });
    startMotion(
      (x, y) {
        if (!mounted) return;
        motion = true;
        waiting = false;
        hint = 'Tilt gently • Drag to switch to touch';
        aim(x, y);
      },
      (reason) {
        if (mounted) touch(reason);
      },
    );
  }

  Widget controls() => Column(
    mainAxisSize: MainAxisSize.min,
    children: [
      Text(
        hint,
        textAlign: TextAlign.center,
        style: const TextStyle(color: Color(0xffffde95)),
      ),
      Wrap(
        alignment: WrapAlignment.center,
        spacing: 10,
        children: [
          FilledButton.icon(
            onPressed: waiting
                ? null
                : motion
                ? () => centerMotion()
                : enable,
            icon: const Icon(Icons.screen_rotation),
            label: Text(motion ? 'Recenter' : 'Enable tilt'),
          ),
          OutlinedButton(onPressed: () => touch(), child: const Text('Touch')),
        ],
      ),
    ],
  );
  @override
  void dispose() {
    if (motion || waiting) stopMotion();
    timer?.cancel();
    input?.close();
    super.dispose();
  }

  Future<void> connect() async {
    final stream = StreamController<TorchState>();
    input = stream;
    setState(() => failed = false);
    dirty = point != null;
    timer = Timer.periodic(const Duration(milliseconds: 67), (_) {
      if (dirty && point != null && !stream.isClosed) {
        stream.add(point!);
        dirty = false;
      }
    });
    try {
      await client.game.sendPlayerTorch(p.roomCode, p.playerKey, stream.stream);
    } catch (_) {
      /* The reconnect button reuses the player's existing ticket. */
    } finally {
      timer?.cancel();
      unawaited(stream.close());
      if (mounted) setState(() => failed = true);
    }
  }

  @override
  Widget build(BuildContext context) => RoundScreen(
    code: p.roomCode,
    accessKey: p.playerKey,
    onStart: connect,
    lobby: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(Icons.flare, size: 100, color: light(p.color)),
        const Text(
          'You’re in!',
          style: TextStyle(fontSize: 34, fontWeight: FontWeight.w900),
        ),
        const SizedBox(height: 8),
        const Text('Waiting for the host to start.'),
        const SizedBox(height: 20),
        controls(),
        if (motion)
          SizedBox(
            height: 112,
            width: 220,
            child: LightField(points: [?point]),
          ),
      ],
    ),
    live: failed
        ? FilledButton(onPressed: connect, child: const Text('Reconnect torch'))
        : Column(
            children: [
              Expanded(
                child: LayoutBuilder(
                  builder: (_, box) {
                    void move(Offset o) {
                      if (motion || waiting) touch();
                      aim(
                        (o.dx / box.maxWidth).clamp(0, 1),
                        (o.dy / box.maxHeight).clamp(0, 1),
                      );
                    }

                    return Listener(
                      behavior: HitTestBehavior.opaque,
                      onPointerDown: (e) => move(e.localPosition),
                      onPointerMove: (e) => move(e.localPosition),
                      child: LightField(points: [?point]),
                    );
                  },
                ),
              ),
              controls(),
            ],
          ),
  );
}

Color light(String hex) =>
    Color(0xff000000 | int.parse(hex.substring(1), radix: 16));

class RoundScreen extends StatefulWidget {
  const RoundScreen({
    super.key,
    required this.code,
    required this.accessKey,
    required this.lobby,
    required this.live,
    required this.onStart,
    this.refresh,
  });
  final String code, accessKey;
  final Widget lobby, live;
  final VoidCallback onStart;
  final Future<void> Function()? refresh;
  @override
  State<RoundScreen> createState() => _RoundState();
}

class _RoundState extends State<RoundScreen> {
  Timer? timer;
  int seconds = 0;
  bool offline = false, ended = false;
  @override
  void initState() {
    super.initState();
    poll();
  }

  @override
  void dispose() {
    timer?.cancel();
    super.dispose();
  }

  Future<void> poll() async {
    try {
      final n = await client.room
          .status(widget.code, widget.accessKey)
          .timeout(const Duration(seconds: 5));
      if (!mounted) return;
      if (n == 0) await widget.refresh?.call();
      if (!mounted) return;
      if (seconds == 0 && n > 0) widget.onStart();
      setState(() {
        seconds = n;
        offline = false;
      });
    } on RoomException {
      if (mounted) {
        stopMotion();
        setState(() => ended = true);
      }
      return;
    } catch (_) {
      if (mounted) setState(() => offline = true);
    }
    if (mounted) timer = Timer(const Duration(seconds: 1), poll);
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: Text(
        widget.code,
        style: const TextStyle(letterSpacing: 3, fontWeight: FontWeight.bold),
      ),
      actions: [
        Padding(
          padding: const EdgeInsets.only(right: 18),
          child: Text(
            ended
                ? 'Closed'
                : offline
                ? 'Reconnecting…'
                : seconds == 0
                ? 'Lobby'
                : '${seconds}s',
            style: const TextStyle(color: Color(0xffffcb66), fontSize: 18),
          ),
        ),
      ],
    ),
    body: SafeArea(
      child: Center(
        child: ended
            ? Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    seconds == 0 ? 'Room closed' : 'Round over',
                    style: Theme.of(context).textTheme.headlineMedium,
                  ),
                  const SizedBox(height: 22),
                  FilledButton(
                    onPressed: () => Navigator.pop(context),
                    child: const Text('Back to rooms'),
                  ),
                ],
              )
            : seconds > 0
            ? widget.live
            : SingleChildScrollView(
                padding: const EdgeInsets.all(22),
                child: widget.lobby,
              ),
      ),
    ),
  );
}

class LightField extends StatelessWidget {
  const LightField({super.key, required this.points});
  final List<TorchState> points;
  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (_, box) => Stack(
      fit: StackFit.expand,
      children: [
        const ColoredBox(color: Color(0xff101b2c)),
        if (points.isEmpty)
          const Center(
            child: Text(
              'Drag on your phone to shine',
              style: TextStyle(color: Colors.white60),
            ),
          ),
        for (final point in points)
          Positioned(
            left: point.x * box.maxWidth - 100,
            top: point.y * box.maxHeight - 100,
            width: 200,
            height: 200,
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: RadialGradient(
                  colors: [
                    Colors.white,
                    light(point.color),
                    light(point.color).withAlpha(100),
                    light(point.color).withAlpha(0),
                  ],
                  stops: const [0, .09, .38, 1],
                ),
              ),
            ),
          ),
      ],
    ),
  );
}
