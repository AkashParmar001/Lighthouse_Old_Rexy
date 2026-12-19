import 'dart:math' as math;
import 'dart:ui';

import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:material_ui/material_ui.dart';

import 'main.dart';

/// Underwater expedition completion screen for Torch Together.
///
/// Matches the cinematic centered layout of the Result Page visual reference
/// while reusing the existing `assets/images/underwater_city.png` background,
/// `assets/images/torch_together_logo.png`, `assets/images/glass_background.png`,
/// [Palette], and [DecorFallback] from `lib/main.dart`.
///
/// For live multiplayer sessions, always pass real expedition results into the
/// default constructor so sample preview data is never shown. For UI previews,
/// use [ResultPage.preview].
class ResultPage extends StatefulWidget {
  /// Standard number of clues in a Torch Together expedition.
  static const int defaultTotalClues = 10;

  /// Supported player count boundaries for the expedition.
  static const int minPlayers = 2;
  static const int maxPlayers = 12;

  /// Sample player names reserved strictly for [ResultPage.preview].
  static const List<String> samplePlayers = [
    'CaptainNova',
    'CoralScout',
    'TideKeeper',
    'AbyssWalker',
  ];

  /// Room code shown in the top-right pill (for example `'TIDE-2048'`).
  final String roomCode;

  /// Formatted total expedition duration (for example `'18:42'`).
  /// Defaults to `'--:--'` so real sessions never show fake timing.
  final String totalTime;

  /// Actual number of clues discovered out of [totalClues].
  final int cluesDiscovered;

  /// Total clues in the expedition (defaults to [defaultTotalClues] = 10).
  final int totalClues;

  /// Actual participating explorer display names for the completed expedition.
  final List<String> players;

  /// Team result label displayed in the emblem banner and result stat card.
  final String teamStatus;

  /// Optional explicit outcome override. When omitted, derived from [teamStatus].
  final bool? isVictory;

  /// Optional congratulatory / summary headline under the main title.
  final String? headlineText;

  /// Optional supporting sentence under [headlineText].
  final String? completionNote;

  /// Synchronous callback invoked when "PLAY AGAIN" is tapped.
  final VoidCallback? onPlayAgain;

  /// Optional async callback invoked when "PLAY AGAIN" is tapped.
  /// Handles loading state, prevents duplicate requests, and displays errors.
  final Future<void> Function()? onPlayAgainAsync;

  /// External loading flag for "PLAY AGAIN" when controlled by parent state.
  final bool isPlayAgainLoading;

  /// External error message shown above the buttons when controlled by parent state.
  final String? playAgainError;

  /// Callback invoked when "RETURN TO LOBBY" is tapped.
  /// Defaults to `Navigator.of(context).maybePop()` when omitted.
  final VoidCallback? onReturnToLobby;

  const ResultPage({
    super.key,
    this.roomCode = '',
    this.totalTime = '--:--',
    this.cluesDiscovered = 0,
    this.totalClues = defaultTotalClues,
    this.players = const [],
    this.teamStatus = 'PENDING',
    this.isVictory,
    this.headlineText,
    this.completionNote,
    this.onPlayAgain,
    this.onPlayAgainAsync,
    this.isPlayAgainLoading = false,
    this.playAgainError,
    this.onReturnToLobby,
  });

  /// Creates a preview instance with clearly identified sample data.
  factory ResultPage.preview({
    Key? key,
    String roomCode = 'TIDE-2048',
    String totalTime = '18:42',
    int cluesDiscovered = 7,
    int totalClues = defaultTotalClues,
    List<String> players = samplePlayers,
    String teamStatus = 'VICTORY',
    bool? isVictory = true,
    VoidCallback? onPlayAgain,
    Future<void> Function()? onPlayAgainAsync,
    VoidCallback? onReturnToLobby,
  }) {
    return ResultPage(
      key: key,
      roomCode: roomCode,
      totalTime: totalTime,
      cluesDiscovered: cluesDiscovered,
      totalClues: totalClues,
      players: players,
      teamStatus: teamStatus,
      isVictory: isVictory,
      onPlayAgain: onPlayAgain,
      onPlayAgainAsync: onPlayAgainAsync,
      onReturnToLobby: onReturnToLobby,
    );
  }

  @override
  State<ResultPage> createState() => _ResultPageState();
}

class _ResultPageState extends State<ResultPage> {
  bool _internalLoading = false;
  String? _internalError;

  bool get _isBusy => widget.isPlayAgainLoading || _internalLoading;

  String? get _activeError => widget.playAgainError ?? _internalError;

  bool get _isSuccess {
    if (widget.isVictory != null) return widget.isVictory!;
    final status = widget.teamStatus.trim().toUpperCase();
    if (status.contains('FAIL') ||
        status.contains('UNSUCCESS') ||
        status.contains('DEFEAT') ||
        status.contains('LOST') ||
        status.contains('TIMEOUT') ||
        status.contains('INCOMPLETE')) {
      return false;
    }
    return status.contains('VICTOR') ||
        status.contains('SUCCESS') ||
        status.contains('COMPLET') ||
        status.contains('WIN');
  }

  int get _safeTotalClues => math.max(1, widget.totalClues);

  int get _safeCluesDiscovered =>
      widget.cluesDiscovered.clamp(0, _safeTotalClues);

  String get _resolvedHeadline {
    if (widget.headlineText != null) return widget.headlineText!;
    return _isSuccess ? 'Well Done, Explorers!' : 'So Close, Explorers!';
  }

  String get _resolvedNote {
    if (widget.completionNote != null) return widget.completionNote!;
    if (_isSuccess) {
      return _safeCluesDiscovered >= _safeTotalClues
          ? 'Together, you uncovered every secret of the lost city.'
          : 'Together, you uncovered the mystery.';
    }
    return 'You discovered $_safeCluesDiscovered of $_safeTotalClues clues. Rally your team and try again.';
  }

  String get _bannerLabel {
    final normalized = widget.teamStatus.trim().toUpperCase();
    if (normalized.isEmpty) {
      return _isSuccess ? 'TEAM VICTORY' : 'EXPEDITION ENDED';
    }
    if (normalized.startsWith('TEAM ') || normalized.startsWith('EXPEDITION ')) {
      return normalized;
    }
    return 'TEAM $normalized';
  }

  Future<void> _handlePlayAgain() async {
    if (_isBusy) return;

    if (widget.onPlayAgainAsync != null) {
      setState(() {
        _internalLoading = true;
        _internalError = null;
      });
      try {
        await widget.onPlayAgainAsync!();
      } catch (error) {
        if (!mounted) return;
        final message = error.toString().replaceFirst('Exception: ', '').trim();
        setState(() {
          _internalError = message.isEmpty
              ? 'Unable to start a new expedition. Please try again.'
              : message;
        });
      } finally {
        if (mounted) {
          setState(() {
            _internalLoading = false;
          });
        }
      }
      return;
    }

    widget.onPlayAgain?.call();
  }

  Future<void> _copyRoomCode() async {
    if (widget.roomCode.trim().isEmpty) return;
    await Clipboard.setData(ClipboardData(text: widget.roomCode));
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          'Copied room code ${widget.roomCode}',
          style: const TextStyle(color: Palette.ivory),
        ),
        backgroundColor: const Color(0xE6062930),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isSuccess = _isSuccess;
    final hasRoomCode = widget.roomCode.trim().isNotEmpty;
    final canTriggerPlayAgain =
        widget.onPlayAgain != null || widget.onPlayAgainAsync != null;

    return Scaffold(
      backgroundColor: Palette.deep,
      body: LayoutBuilder(
        builder: (context, screen) {
          final compact = screen.maxWidth < 860;
          final narrow = screen.maxWidth < 560;
          final short = screen.maxHeight < 700;
          final side = compact ? 18.0 : 32.0;
          final topPad = short ? 8.0 : 12.0;
          final bottomPad = short ? 12.0 : 16.0;
          final safeVertical = MediaQuery.paddingOf(context).vertical;

          return Stack(
            fit: StackFit.expand,
            children: [
              // Existing underwater lost-city background asset (unchanged).
              Image.asset(
                'assets/images/underwater_city.png',
                fit: BoxFit.cover,
                errorBuilder: (_, _, _) => const DecorFallback(),
              ),

              // Atmospheric vertical gradient matching HostLobby.
              const DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      Color(0x66001B20),
                      Color(0x55306D62),
                      Color(0xD900171C),
                    ],
                    stops: [0, .48, 1],
                  ),
                ),
              ),

              // Subtle vignette framing so the glowing center reads cleanly.
              const IgnorePointer(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: RadialGradient(
                      center: Alignment(0, -0.05),
                      radius: 0.92,
                      colors: [
                        Color(0x0000181D),
                        Color(0x8A001318),
                      ],
                    ),
                  ),
                ),
              ),

              // Ambient top teal light glow matching HostLobby.
              Positioned(
                top: -100,
                left: screen.maxWidth * .25,
                child: IgnorePointer(
                  child: Container(
                    width: 470,
                    height: 300,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: const Color(0xFF70E5C4).withValues(alpha: .09),
                      boxShadow: [
                        BoxShadow(
                          color: const Color(0xFF42D8B7).withValues(alpha: .16),
                          blurRadius: 120,
                          spreadRadius: 35,
                        ),
                      ],
                    ),
                  ),
                ),
              ),

              SafeArea(
                child: SingleChildScrollView(
                  padding: EdgeInsets.fromLTRB(side, topPad, side, bottomPad),
                  child: Center(
                    child: ConstrainedBox(
                      constraints: BoxConstraints(
                        maxWidth: 1120,
                        minHeight: math.max(
                          0,
                          screen.maxHeight -
                              safeVertical -
                              topPad -
                              bottomPad -
                              2,
                        ),
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          // Top logo + room code row, followed by centered title stack.
                          Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              _TopHeaderRow(
                                roomCode: widget.roomCode,
                                hasRoomCode: hasRoomCode,
                                compact: compact,
                                narrow: narrow,
                                short: short,
                                onCopyRoomCode: _copyRoomCode,
                              ),
                              SizedBox(height: short ? 2 : 4),
                              _ResultHeroHeader(
                                compact: compact,
                                short: short,
                                isSuccess: isSuccess,
                                headline: _resolvedHeadline,
                                supportingText: _resolvedNote,
                              ),
                              SizedBox(height: short ? 6 : 8),
                              _VictoryEmblemSection(
                                size: short ? 132 : (compact ? 142 : 156),
                                isSuccess: isSuccess,
                                bannerLabel: _bannerLabel,
                              ),
                            ],
                          ),

                          // 4 horizontal glass stat cards + Expedition Team section.
                          Padding(
                            padding: EdgeInsets.symmetric(
                              vertical: short ? 8 : 10,
                            ),
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                ConstrainedBox(
                                  constraints:
                                      const BoxConstraints(maxWidth: 960),
                                  child: _StatisticsRow(
                                    totalTime: widget.totalTime,
                                    cluesDiscovered: _safeCluesDiscovered,
                                    totalClues: _safeTotalClues,
                                    playerCount: widget.players.length,
                                    teamStatus: widget.teamStatus,
                                    isSuccess: isSuccess,
                                    compact: compact,
                                    short: short,
                                  ),
                                ),
                                SizedBox(height: short ? 10 : 16),
                                ConstrainedBox(
                                  constraints:
                                      const BoxConstraints(maxWidth: 900),
                                  child: _ExpeditionTeamSection(
                                    players: widget.players,
                                    short: short,
                                    isSuccess: isSuccess,
                                  ),
                                ),
                              ],
                            ),
                          ),

                          // Optional error banner + bottom pill buttons.
                          Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              if (_activeError != null) ...[
                                _ErrorBanner(message: _activeError!),
                                const SizedBox(height: 10),
                              ],
                              _ActionButtonsRow(
                                narrow: narrow,
                                short: short,
                                isBusy: _isBusy,
                                playAgainEnabled: canTriggerPlayAgain,
                                onReturnToLobby:
                                    widget.onReturnToLobby ??
                                    () => Navigator.of(context).maybePop(),
                                onPlayAgain: _handlePlayAgain,
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

/// Top row with the Torch Together logo on the left and copyable room code pill on the right.
class _TopHeaderRow extends StatelessWidget {
  final String roomCode;
  final bool hasRoomCode;
  final bool compact;
  final bool narrow;
  final bool short;
  final VoidCallback onCopyRoomCode;

  const _TopHeaderRow({
    required this.roomCode,
    required this.hasRoomCode,
    required this.compact,
    required this.narrow,
    required this.short,
    required this.onCopyRoomCode,
  });

  @override
  Widget build(BuildContext context) {
    final logoWidth = narrow ? 150.0 : (compact ? 195.0 : 225.0);
    final logoHeight = short ? 42.0 : (narrow ? 44.0 : 52.0);
    final pillText = hasRoomCode
        ? (narrow ? roomCode : 'ROOM CODE: $roomCode')
        : 'EXPEDITION RESULT';

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Flexible(
          child: SizedBox(
            width: logoWidth,
            height: logoHeight,
            child: Image.asset(
              'assets/images/torch_together_logo.png',
              fit: BoxFit.contain,
              alignment: Alignment.centerLeft,
              errorBuilder: (_, _, _) => Text(
                'TORCH TOGETHER',
                style: GoogleFonts.montserrat(
                  color: Palette.paleGold,
                  fontSize: narrow ? 13 : 16,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 2,
                ),
              ),
            ),
          ),
        ),
        const SizedBox(width: 12),
        Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: hasRoomCode ? onCopyRoomCode : null,
            borderRadius: BorderRadius.circular(28),
            child: Container(
              padding: EdgeInsets.symmetric(
                horizontal: narrow ? 12 : 16,
                vertical: short ? 6 : 8,
              ),
              decoration: BoxDecoration(
                color: const Color(0xCC061C22),
                borderRadius: BorderRadius.circular(28),
                border: Border.all(
                  color: Palette.paleGold.withValues(alpha: .55),
                  width: 1.2,
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: .35),
                    blurRadius: 10,
                    offset: const Offset(0, 3),
                  ),
                ],
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    pillText,
                    style: TextStyle(
                      color: Palette.ivory,
                      fontFamily: 'Arial',
                      fontSize: narrow ? 10.5 : 12,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 1.2,
                    ),
                  ),
                  if (hasRoomCode) ...[
                    const SizedBox(width: 8),
                    Icon(
                      Icons.copy_rounded,
                      color: Palette.paleGold,
                      size: narrow ? 14 : 16,
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}

/// Centered gold title, tapered diamond divider, and italic congratulatory message.
class _ResultHeroHeader extends StatelessWidget {
  final bool compact;
  final bool short;
  final bool isSuccess;
  final String headline;
  final String supportingText;

  const _ResultHeroHeader({
    required this.compact,
    required this.short,
    required this.isSuccess,
    required this.headline,
    required this.supportingText,
  });

  @override
  Widget build(BuildContext context) {
    final titleColors = isSuccess
        ? const [
            Color(0xFFFFF5D4),
            Color(0xFFE8C477),
            Color(0xFFB88132),
          ]
        : const [
            Color(0xFFFFE7C2),
            Color(0xFFD6A46A),
            Color(0xFF9C6938),
          ];

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        FittedBox(
          fit: BoxFit.scaleDown,
          child: ShaderMask(
            shaderCallback: (bounds) => LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: titleColors,
            ).createShader(bounds),
            child: Text(
              'EXPEDITION COMPLETE',
              textAlign: TextAlign.center,
              style: GoogleFonts.cormorantGaramond(
                color: Colors.white,
                fontWeight: FontWeight.w700,
                fontStyle: FontStyle.italic,
                fontSize: short ? 34 : (compact ? 38 : 50),
                letterSpacing: compact ? 1.5 : 2.6,
                height: 0.96,
                shadows: const [
                  Shadow(
                    color: Colors.black,
                    blurRadius: 18,
                    offset: Offset(0, 4),
                  ),
                ],
              ),
            ),
          ),
        ),
        SizedBox(height: short ? 4 : 6),
        ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 680),
          child: const _GoldDiamondDivider(glow: true),
        ),
        SizedBox(height: short ? 3 : 5),
        Text(
          headline,
          textAlign: TextAlign.center,
          style: GoogleFonts.cormorantGaramond(
            color: Palette.ivory,
            fontSize: short ? 20 : (compact ? 22 : 28),
            fontWeight: FontWeight.w700,
            fontStyle: FontStyle.italic,
            letterSpacing: 0.5,
            height: 1.05,
            shadows: const [
              Shadow(
                color: Colors.black87,
                blurRadius: 12,
                offset: Offset(0, 2),
              ),
            ],
          ),
        ),
        const SizedBox(height: 2),
        Text(
          supportingText,
          textAlign: TextAlign.center,
          style: GoogleFonts.montserrat(
            color: Palette.ivory.withValues(alpha: .94),
            fontSize: short ? 11 : (compact ? 11.5 : 13),
            fontWeight: FontWeight.w500,
            fontStyle: FontStyle.italic,
            letterSpacing: 0.3,
            shadows: const [
              Shadow(
                color: Colors.black87,
                blurRadius: 10,
                offset: Offset(0, 2),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

/// Glowing circular torch-compass emblem flanked by golden laurel branches
/// and anchored by an overlapping status plaque.
class _VictoryEmblemSection extends StatelessWidget {
  final double size;
  final bool isSuccess;
  final String bannerLabel;

  const _VictoryEmblemSection({
    required this.size,
    required this.isSuccess,
    required this.bannerLabel,
  });

  @override
  Widget build(BuildContext context) {
    final totalWidth = size * 1.65;
    final sealSize = size * 0.78;
    final glowColor = isSuccess
        ? const Color(0xFFFFD670)
        : const Color(0xFFD9955A);

    return SizedBox(
      width: totalWidth,
      height: size * 0.96,
      child: Stack(
        alignment: Alignment.center,
        clipBehavior: Clip.none,
        children: [
          // Soft radiant burst behind the emblem.
          Positioned.fill(
            child: IgnorePointer(
              child: CustomPaint(
                painter: _RadialGlowBurstPainter(glowColor: glowColor),
              ),
            ),
          ),

          // Symmetrical golden laurel branches flanking the seal.
          Positioned(
            top: size * 0.06,
            child: CustomPaint(
              size: Size(size * 1.48, size * 0.78),
              painter: _LaurelWreathPainter(isSuccess: isSuccess),
            ),
          ),

          // Central golden compass-torch medallion.
          Positioned(
            top: size * 0.02,
            child: Container(
              width: sealSize,
              height: sealSize,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: glowColor.withValues(alpha: .42),
                    blurRadius: 28,
                    spreadRadius: 4,
                  ),
                  const BoxShadow(
                    color: Colors.black54,
                    blurRadius: 14,
                    offset: Offset(0, 5),
                  ),
                ],
              ),
              child: CustomPaint(
                painter: _CompassTorchSealPainter(isSuccess: isSuccess),
              ),
            ),
          ),

          // Overlapping beveled status ribbon plaque.
          Positioned(
            bottom: 0,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 6),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: isSuccess
                      ? const [
                          Color(0xF00B2A2E),
                          Color(0xF5071C20),
                        ]
                      : const [
                          Color(0xF0321B1A),
                          Color(0xF51F1010),
                        ],
                ),
                borderRadius: BorderRadius.circular(18),
                border: Border.all(
                  color: isSuccess
                      ? Palette.paleGold
                      : const Color(0xFFD9955A),
                  width: 1.6,
                ),
                boxShadow: [
                  BoxShadow(
                    color: glowColor.withValues(alpha: .28),
                    blurRadius: 14,
                  ),
                  const BoxShadow(
                    color: Colors.black54,
                    blurRadius: 10,
                    offset: Offset(0, 4),
                  ),
                ],
              ),
              child: Text(
                bannerLabel,
                style: TextStyle(
                  color: isSuccess
                      ? Palette.paleGold
                      : const Color(0xFFFFD6B0),
                  fontFamily: 'Georgia',
                  fontSize: size < 140 ? 11.5 : 13,
                  fontWeight: FontWeight.w900,
                  letterSpacing: 1.6,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Paints soft underwater golden light rays behind the achievement emblem.
class _RadialGlowBurstPainter extends CustomPainter {
  final Color glowColor;

  _RadialGlowBurstPainter({required this.glowColor});

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height * 0.44);
    final radius = size.height * 0.72;

    final haloPaint = Paint()
      ..shader = RadialGradient(
        colors: [
          glowColor.withValues(alpha: .42),
          glowColor.withValues(alpha: .16),
          glowColor.withValues(alpha: 0),
        ],
        stops: const [0, 0.45, 1],
      ).createShader(Rect.fromCircle(center: center, radius: radius));

    canvas.drawCircle(center, radius, haloPaint);

    // Subtle soft sunbeams radiating outward.
    const rayCount = 12;
    for (int i = 0; i < rayCount; i++) {
      final angle = (i * 2 * math.pi / rayCount) - math.pi / 2;
      final rayPath = Path()
        ..moveTo(center.dx, center.dy)
        ..lineTo(
          center.dx + math.cos(angle - 0.08) * radius,
          center.dy + math.sin(angle - 0.08) * radius,
        )
        ..lineTo(
          center.dx + math.cos(angle + 0.08) * radius,
          center.dy + math.sin(angle + 0.08) * radius,
        )
        ..close();

      final rayPaint = Paint()
        ..shader = RadialGradient(
          colors: [
            glowColor.withValues(alpha: .18),
            glowColor.withValues(alpha: 0),
          ],
        ).createShader(Rect.fromCircle(center: center, radius: radius));

      canvas.drawPath(rayPath, rayPaint);
    }
  }

  @override
  bool shouldRepaint(covariant _RadialGlowBurstPainter oldDelegate) =>
      oldDelegate.glowColor != glowColor;
}

/// Paints symmetrical golden laurel branches on either side of the seal.
class _LaurelWreathPainter extends CustomPainter {
  final bool isSuccess;

  _LaurelWreathPainter({required this.isSuccess});

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height * 0.50);
    final arcRadius = size.height * 0.52;

    final stemColor = isSuccess
        ? const Color(0xFFD9B45F)
        : const Color(0xFFB38354);
    final leafLight = isSuccess
        ? const Color(0xFFFFF0C2)
        : const Color(0xFFE7C19A);
    final leafDark = isSuccess
        ? const Color(0xFFB58031)
        : const Color(0xFF8B5D36);

    for (final side in [-1.0, 1.0]) {
      final stemPaint = Paint()
        ..color = stemColor
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.0
        ..strokeCap = StrokeCap.round;

      final stemPath = Path();
      const leafCount = 7;
      for (int i = 0; i < leafCount; i++) {
        final t = i / (leafCount - 1);
        final angle = side < 0
            ? (math.pi * 0.66) + t * (math.pi * 0.56)
            : (math.pi * 0.34) - t * (math.pi * 0.56);

        final point = Offset(
          center.dx + math.cos(angle) * arcRadius,
          center.dy + math.sin(angle) * arcRadius,
        );

        if (i == 0) {
          stemPath.moveTo(point.dx, point.dy);
        } else {
          stemPath.lineTo(point.dx, point.dy);
        }

        final leafLength = 13.0 - (t - 0.35).abs() * 5.0;
        final leafWidth = 4.6;
        final tangent = side < 0 ? angle + math.pi / 2 : angle - math.pi / 2;

        _drawLeaf(
          canvas,
          point,
          tangent - side * 0.55,
          leafLength,
          leafWidth,
          leafLight,
          leafDark,
        );
        _drawLeaf(
          canvas,
          point,
          tangent + side * 0.55,
          leafLength * 0.9,
          leafWidth * 0.92,
          leafLight,
          leafDark,
        );
      }
      canvas.drawPath(stemPath, stemPaint);
    }
  }

  void _drawLeaf(
    Canvas canvas,
    Offset base,
    double angle,
    double length,
    double width,
    Color light,
    Color dark,
  ) {
    canvas.save();
    canvas.translate(base.dx, base.dy);
    canvas.rotate(angle);

    final path = Path()
      ..moveTo(0, 0)
      ..quadraticBezierTo(length * 0.45, -width, length, 0)
      ..quadraticBezierTo(length * 0.45, width, 0, 0)
      ..close();

    final paint = Paint()
      ..shader = LinearGradient(
        colors: [dark, light],
        begin: Alignment.centerLeft,
        end: Alignment.centerRight,
      ).createShader(Rect.fromLTWH(0, -width, length, width * 2));

    canvas.drawPath(path, paint);
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _LaurelWreathPainter oldDelegate) =>
      oldDelegate.isSuccess != isSuccess;
}

/// Paints the metallic golden compass seal with a glowing torch in the center.
class _CompassTorchSealPainter extends CustomPainter {
  final bool isSuccess;

  _CompassTorchSealPainter({required this.isSuccess});

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final outerR = size.width / 2 - 2;
    final innerR = outerR * 0.80;

    final primaryGold = isSuccess
        ? const Color(0xFFFFF2C9)
        : const Color(0xFFF3CFA8);
    final midGold = isSuccess
        ? const Color(0xFFD9A84E)
        : const Color(0xFFB77B46);
    final darkGold = isSuccess
        ? const Color(0xFF7D531A)
        : const Color(0xFF623819);

    // Outer metallic bevel ring.
    final ringPaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [primaryGold, midGold, darkGold, primaryGold],
        stops: const [0, 0.35, 0.72, 1],
      ).createShader(Rect.fromCircle(center: center, radius: outerR));
    canvas.drawCircle(center, outerR, ringPaint);

    // Recessed warm bronze-teal compass face.
    final facePaint = Paint()
      ..shader = RadialGradient(
        center: const Alignment(0, -0.2),
        radius: 0.9,
        colors: isSuccess
            ? const [Color(0xFF4F3814), Color(0xFF1F160A)]
            : const [Color(0xFF3E2219), Color(0xFF1A0F0B)],
      ).createShader(Rect.fromCircle(center: center, radius: innerR));
    canvas.drawCircle(center, innerR, facePaint);

    // Inner decorative concentric ring.
    final guidePaint = Paint()
      ..color = primaryGold.withValues(alpha: .72)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.3;
    canvas.drawCircle(center, innerR * 0.96, guidePaint);
    canvas.drawCircle(center, innerR * 0.70, guidePaint..strokeWidth = 0.9);

    // Subtle 8-point compass rose behind the torch.
    final starPaint = Paint()..color = midGold.withValues(alpha: .65);
    for (int i = 0; i < 8; i++) {
      final angle = i * math.pi / 4;
      final tipLen = i.isEven ? innerR * 0.94 : innerR * 0.62;
      final halfW = i.isEven ? innerR * 0.11 : innerR * 0.08;
      final tip = Offset(
        center.dx + math.cos(angle) * tipLen,
        center.dy + math.sin(angle) * tipLen,
      );
      final left = Offset(
        center.dx + math.cos(angle - math.pi / 2) * halfW,
        center.dy + math.sin(angle - math.pi / 2) * halfW,
      );
      final right = Offset(
        center.dx + math.cos(angle + math.pi / 2) * halfW,
        center.dy + math.sin(angle + math.pi / 2) * halfW,
      );
      final path = Path()
        ..moveTo(tip.dx, tip.dy)
        ..lineTo(left.dx, left.dy)
        ..lineTo(right.dx, right.dy)
        ..close();
      canvas.drawPath(path, starPaint);
    }

    // Center torch silhouette (handle + crossbar + luminous flame).
    final handlePaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.centerLeft,
        end: Alignment.centerRight,
        colors: [darkGold, primaryGold, darkGold],
      ).createShader(
        Rect.fromCenter(
          center: Offset(center.dx, center.dy + innerR * 0.25),
          width: innerR * 0.42,
          height: innerR * 0.8,
        ),
      );

    // Torch bowl & crossbar.
    final barW = innerR * 0.56;
    final barY = center.dy + innerR * 0.06;
    final bodyPath = Path()
      ..moveTo(center.dx - barW * 0.52, barY)
      ..lineTo(center.dx + barW * 0.52, barY)
      ..lineTo(center.dx + barW * 0.34, barY + innerR * 0.14)
      ..lineTo(center.dx + innerR * 0.11, barY + innerR * 0.18)
      ..lineTo(center.dx + innerR * 0.05, center.dy + innerR * 0.68)
      ..lineTo(center.dx - innerR * 0.05, center.dy + innerR * 0.68)
      ..lineTo(center.dx - innerR * 0.11, barY + innerR * 0.18)
      ..lineTo(center.dx - barW * 0.34, barY + innerR * 0.14)
      ..close();
    canvas.drawPath(bodyPath, handlePaint);

    // Outer flame.
    final flameBottom = barY - innerR * 0.02;
    final flameTop = center.dy - innerR * 0.72;
    final flamePath = Path()
      ..moveTo(center.dx, flameBottom)
      ..cubicTo(
        center.dx - innerR * 0.36,
        flameBottom - innerR * 0.05,
        center.dx - innerR * 0.30,
        center.dy - innerR * 0.38,
        center.dx - innerR * 0.04,
        flameTop + innerR * 0.10,
      )
      ..quadraticBezierTo(
        center.dx + innerR * 0.05,
        flameTop - innerR * 0.08,
        center.dx + innerR * 0.03,
        flameTop + innerR * 0.04,
      )
      ..cubicTo(
        center.dx + innerR * 0.28,
        center.dy - innerR * 0.38,
        center.dx + innerR * 0.36,
        flameBottom - innerR * 0.06,
        center.dx,
        flameBottom,
      )
      ..close();

    final outerFlamePaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.bottomCenter,
        end: Alignment.topCenter,
        colors: isSuccess
            ? const [Color(0xFFFFA834), Color(0xFFFFE590), Color(0xFFFFFDF0)]
            : const [Color(0xFFC46A2B), Color(0xFFE7A96D), Color(0xFFFFE2C0)],
      ).createShader(
        Rect.fromLTRB(
          center.dx - innerR * 0.35,
          flameTop,
          center.dx + innerR * 0.35,
          flameBottom,
        ),
      );
    canvas.drawPath(flamePath, outerFlamePaint);

    // Inner bright flame core.
    final corePath = Path()
      ..moveTo(center.dx, flameBottom - innerR * 0.03)
      ..quadraticBezierTo(
        center.dx - innerR * 0.14,
        center.dy - innerR * 0.14,
        center.dx,
        center.dy - innerR * 0.36,
      )
      ..quadraticBezierTo(
        center.dx + innerR * 0.14,
        center.dy - innerR * 0.14,
        center.dx,
        flameBottom - innerR * 0.03,
      )
      ..close();
    canvas.drawPath(
      corePath,
      Paint()..color = const Color(0xFFFFFBE6).withValues(alpha: .9),
    );
  }

  @override
  bool shouldRepaint(covariant _CompassTorchSealPainter oldDelegate) =>
      oldDelegate.isSuccess != isSuccess;
}

/// Tapered golden hairline divider with a center diamond and optional label.
class _GoldDiamondDivider extends StatelessWidget {
  final String? label;
  final bool glow;

  const _GoldDiamondDivider({this.label, this.glow = false});

  @override
  Widget build(BuildContext context) {
    Widget line(bool left) => Expanded(
          child: Container(
            height: 1.1,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: left
                    ? [
                        Palette.gold.withValues(alpha: 0),
                        Palette.paleGold.withValues(alpha: .88),
                      ]
                    : [
                        Palette.paleGold.withValues(alpha: .88),
                        Palette.gold.withValues(alpha: 0),
                      ],
              ),
              boxShadow: glow
                  ? [
                      BoxShadow(
                        color: Palette.paleGold.withValues(alpha: .35),
                        blurRadius: 6,
                      ),
                    ]
                  : null,
            ),
          ),
        );

    Widget diamond() => Transform.rotate(
          angle: math.pi / 4,
          child: Container(
            width: 6,
            height: 6,
            decoration: BoxDecoration(
              color: Palette.paleGold,
              boxShadow: glow
                  ? [
                      BoxShadow(
                        color: Palette.paleGold.withValues(alpha: .75),
                        blurRadius: 8,
                      ),
                    ]
                  : null,
            ),
          ),
        );

    return Row(
      children: [
        line(true),
        const SizedBox(width: 10),
        diamond(),
        if (label != null) ...[
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14),
            child: Text(
              label!,
              style: const TextStyle(
                color: Palette.paleGold,
                fontFamily: 'Georgia',
                fontSize: 13.5,
                fontWeight: FontWeight.w800,
                letterSpacing: 2.0,
                shadows: [
                  Shadow(
                    color: Colors.black87,
                    blurRadius: 8,
                  ),
                ],
              ),
            ),
          ),
          diamond(),
        ],
        const SizedBox(width: 10),
        line(false),
      ],
    );
  }
}

/// Four horizontal frosted-glass statistic cards matching the reference layout.
class _StatisticsRow extends StatelessWidget {
  final String totalTime;
  final int cluesDiscovered;
  final int totalClues;
  final int playerCount;
  final String teamStatus;
  final bool isSuccess;
  final bool compact;
  final bool short;

  const _StatisticsRow({
    required this.totalTime,
    required this.cluesDiscovered,
    required this.totalClues,
    required this.playerCount,
    required this.teamStatus,
    required this.isSuccess,
    required this.compact,
    required this.short,
  });

  @override
  Widget build(BuildContext context) {
    final cards = [
      _StatGlassCard(
        icon: Icons.schedule_rounded,
        label: 'Total Expedition Time',
        value: totalTime,
        short: short,
      ),
      _StatGlassCard(
        icon: Icons.extension_rounded,
        label: 'Clues Discovered',
        value: '$cluesDiscovered / $totalClues',
        short: short,
      ),
      _StatGlassCard(
        icon: Icons.groups_rounded,
        label: 'Players',
        value: '$playerCount',
        short: short,
      ),
      _StatGlassCard(
        icon: Icons.emoji_events_rounded,
        label: 'Team Result',
        value: teamStatus.toUpperCase(),
        valueColor: isSuccess
            ? Palette.paleGold
            : const Color(0xFFFFC299),
        short: short,
      ),
    ];

    const gap = 14.0;

    return LayoutBuilder(
      builder: (context, constraints) {
        if (constraints.maxWidth >= 680) {
          return Row(
            children: [
              for (int i = 0; i < cards.length; i++) ...[
                Expanded(child: cards[i]),
                if (i < cards.length - 1) const SizedBox(width: gap),
              ],
            ],
          );
        }

        if (constraints.maxWidth >= 340) {
          return Column(
            children: [
              Row(
                children: [
                  Expanded(child: cards[0]),
                  const SizedBox(width: gap),
                  Expanded(child: cards[1]),
                ],
              ),
              const SizedBox(height: gap),
              Row(
                children: [
                  Expanded(child: cards[2]),
                  const SizedBox(width: gap),
                  Expanded(child: cards[3]),
                ],
              ),
            ],
          );
        }

        return Column(
          children: [
            for (int i = 0; i < cards.length; i++) ...[
              cards[i],
              if (i < cards.length - 1) const SizedBox(height: gap),
            ],
          ],
        );
      },
    );
  }
}

/// Individual centered frosted glass statistic card matching the reference style.
class _StatGlassCard extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final Color? valueColor;
  final bool short;

  const _StatGlassCard({
    required this.icon,
    required this.label,
    required this.value,
    this.valueColor,
    required this.short,
  });

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(14),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 8, sigmaY: 8),
        child: Container(
          padding: EdgeInsets.symmetric(
            horizontal: 12,
            vertical: short ? 9 : 13,
          ),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14),
            gradient: const LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                Color(0x88144E54),
                Color(0x9906242B),
              ],
            ),
            image: const DecorationImage(
              image: AssetImage('assets/images/glass_background.png'),
              fit: BoxFit.cover,
              opacity: 0.14,
            ),
            border: Border.all(
              color: const Color(0xFFE5C477).withValues(alpha: .82),
              width: 1.5,
            ),
            boxShadow: [
              BoxShadow(
                color: const Color(0xFF8BE2CF).withValues(alpha: .14),
                blurRadius: 16,
              ),
              BoxShadow(
                color: Colors.black.withValues(alpha: .30),
                blurRadius: 12,
                offset: const Offset(0, 6),
              ),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                icon,
                color: Palette.paleGold,
                size: short ? 21 : 25,
                shadows: [
                  Shadow(
                    color: Palette.paleGold.withValues(alpha: .4),
                    blurRadius: 10,
                  ),
                ],
              ),
              SizedBox(height: short ? 4 : 6),
              Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: Palette.ivory.withValues(alpha: .92),
                  fontFamily: 'Arial',
                  fontSize: short ? 11 : 12,
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(height: 2),
              FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  value,
                  maxLines: 1,
                  style: TextStyle(
                    color: valueColor ?? Palette.ivory,
                    fontFamily: 'Georgia',
                    fontSize: short ? 20 : 24,
                    fontWeight: FontWeight.w900,
                    letterSpacing: 0.8,
                    shadows: const [
                      Shadow(
                        color: Colors.black54,
                        blurRadius: 6,
                        offset: Offset(0, 2),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Centered Expedition Team section with glowing circular explorer medallions.
/// Automatically adapts between 2–4 columns on wider screens and fewer on narrow screens.
class _ExpeditionTeamSection extends StatelessWidget {
  final List<String> players;
  final bool short;
  final bool isSuccess;

  const _ExpeditionTeamSection({
    required this.players,
    required this.short,
    required this.isSuccess,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        const _GoldDiamondDivider(label: 'EXPEDITION TEAM'),
        SizedBox(height: short ? 10 : 14),
        if (players.isEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 12),
            child: Text(
              'No explorers recorded for this expedition.',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: Palette.ivory.withValues(alpha: .82),
                fontFamily: 'Arial',
                fontSize: 13,
                fontWeight: FontWeight.w600,
              ),
            ),
          )
        else
          LayoutBuilder(
            builder: (context, constraints) {
              final maxCols = constraints.maxWidth >= 660
                  ? 4
                  : constraints.maxWidth >= 420
                  ? 3
                  : 2;
              final dense = players.length > 4;
              final avatarSize = short
                  ? (dense ? 50.0 : 60.0)
                  : (dense ? 56.0 : 72.0);
              const spacing = 22.0;
              final itemWidth = math.min(
                148.0,
                (constraints.maxWidth - (maxCols - 1) * spacing) / maxCols,
              );

              return Wrap(
                alignment: WrapAlignment.center,
                spacing: spacing,
                runSpacing: dense ? 12 : 16,
                children: players
                    .map(
                      (name) => SizedBox(
                        width: math.max(92.0, itemWidth),
                        child: _ExplorerAvatarItem(
                          name: name,
                          size: avatarSize,
                          isSuccess: isSuccess,
                        ),
                      ),
                    )
                    .toList(),
              );
            },
          ),
      ],
    );
  }
}

/// Circular glowing explorer portrait medallion with name label beneath.
class _ExplorerAvatarItem extends StatelessWidget {
  final String name;
  final double size;
  final bool isSuccess;

  const _ExplorerAvatarItem({
    required this.name,
    required this.size,
    required this.isSuccess,
  });

  @override
  Widget build(BuildContext context) {
    final ringColor = isSuccess
        ? const Color(0xFFE5C477)
        : const Color(0xFFD9955A);

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: size,
          height: size,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: const RadialGradient(
              center: Alignment(0, -0.15),
              radius: 0.85,
              colors: [
                Color(0xFF1F7C86),
                Color(0xFF0A3942),
                Color(0xFF051C22),
              ],
            ),
            border: Border.all(
              color: ringColor,
              width: 2.0,
            ),
            boxShadow: [
              BoxShadow(
                color: ringColor.withValues(alpha: .42),
                blurRadius: 16,
                spreadRadius: 1,
              ),
              BoxShadow(
                color: const Color(0xFF5FE3CE).withValues(alpha: .20),
                blurRadius: 10,
              ),
              const BoxShadow(
                color: Colors.black54,
                blurRadius: 10,
                offset: Offset(0, 4),
              ),
            ],
          ),
          child: ClipOval(
            child: CustomPaint(
              painter: _ExplorerSilhouettePainter(),
            ),
          ),
        ),
        const SizedBox(height: 7),
        Text(
          name,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          textAlign: TextAlign.center,
          style: const TextStyle(
            color: Palette.ivory,
            fontFamily: 'Arial',
            fontSize: 13,
            fontWeight: FontWeight.w700,
            letterSpacing: 0.2,
            shadows: [
              Shadow(
                color: Colors.black87,
                blurRadius: 8,
                offset: Offset(0, 1),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

/// Paints a refined underwater explorer silhouette with hat inside the circular frame.
class _ExplorerSilhouettePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    final bodyPaint = Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          Color(0xFF1A5A60),
          Color(0xFF0B2E35),
        ],
      ).createShader(Rect.fromLTWH(0, 0, w, h));

    final rimPaint = Paint()
      ..color = const Color(0xFF8BE2CF).withValues(alpha: .35)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.1;

    // Shoulders / explorer coat.
    final shoulders = Path()
      ..moveTo(w * 0.14, h * 1.02)
      ..quadraticBezierTo(w * 0.22, h * 0.68, w * 0.42, h * 0.64)
      ..lineTo(w * 0.58, h * 0.64)
      ..quadraticBezierTo(w * 0.78, h * 0.68, w * 0.86, h * 1.02)
      ..close();
    canvas.drawPath(shoulders, bodyPaint);
    canvas.drawPath(shoulders, rimPaint);

    // Neck.
    canvas.drawRect(
      Rect.fromLTWH(w * 0.43, h * 0.52, w * 0.14, h * 0.15),
      bodyPaint,
    );

    // Head.
    final headRect = Rect.fromCenter(
      center: Offset(w * 0.5, h * 0.44),
      width: w * 0.27,
      height: h * 0.30,
    );
    canvas.drawOval(headRect, bodyPaint);

    // Classic explorer hat crown.
    final crown = Path()
      ..moveTo(w * 0.31, h * 0.36)
      ..quadraticBezierTo(w * 0.36, h * 0.17, w * 0.50, h * 0.17)
      ..quadraticBezierTo(w * 0.64, h * 0.17, w * 0.69, h * 0.36)
      ..close();
    canvas.drawPath(crown, bodyPaint);
    canvas.drawPath(crown, rimPaint);

    // Hat brim.
    final brimRect = Rect.fromCenter(
      center: Offset(w * 0.5, h * 0.37),
      width: w * 0.56,
      height: h * 0.085,
    );
    canvas.drawOval(brimRect, bodyPaint);
    canvas.drawOval(brimRect, rimPaint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// Subtle error banner displayed when an async "PLAY AGAIN" request fails.
class _ErrorBanner extends StatelessWidget {
  final String message;

  const _ErrorBanner({required this.message});

  @override
  Widget build(BuildContext context) {
    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 560),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          color: const Color(0xE03A1718),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: const Color(0xFFE3936E).withValues(alpha: .8),
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.error_outline_rounded,
              color: Color(0xFFFFCBA4),
              size: 18,
            ),
            const SizedBox(width: 8),
            Flexible(
              child: Text(
                message,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: Palette.ivory,
                  fontFamily: 'Arial',
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Bottom pill-shaped action buttons matching the attached reference image.
class _ActionButtonsRow extends StatelessWidget {
  final bool narrow;
  final bool short;
  final bool isBusy;
  final bool playAgainEnabled;
  final VoidCallback onReturnToLobby;
  final VoidCallback onPlayAgain;

  const _ActionButtonsRow({
    required this.narrow,
    required this.short,
    required this.isBusy,
    required this.playAgainEnabled,
    required this.onReturnToLobby,
    required this.onPlayAgain,
  });

  @override
  Widget build(BuildContext context) {
    final buttonHeight = short ? 46.0 : 50.0;
    final buttonWidth = narrow ? double.infinity : 250.0;
    final radius = BorderRadius.circular(30);

    final returnButton = SizedBox(
      width: buttonWidth,
      height: buttonHeight,
      child: DecoratedBox(
        decoration: BoxDecoration(
          borderRadius: radius,
          gradient: const LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Color(0xDD442725),
              Color(0xE6281515),
            ],
          ),
          border: Border.all(
            color: const Color(0xFFE5C477).withValues(alpha: .92),
            width: 1.7,
          ),
          boxShadow: [
            BoxShadow(
              color: const Color(0xFFE5C477).withValues(alpha: .16),
              blurRadius: 14,
            ),
            const BoxShadow(
              color: Colors.black54,
              blurRadius: 12,
              offset: Offset(0, 5),
            ),
          ],
        ),
        child: ElevatedButton.icon(
          onPressed: isBusy ? null : onReturnToLobby,
          icon: const Icon(
            Icons.chevron_left_rounded,
            size: 24,
            color: Palette.paleGold,
          ),
          label: const Text(
            'RETURN TO LOBBY',
            style: TextStyle(
              fontFamily: 'Georgia',
              fontSize: 13.5,
              fontWeight: FontWeight.w800,
              letterSpacing: 1.3,
            ),
          ),
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.transparent,
            disabledBackgroundColor: Colors.transparent,
            foregroundColor: Palette.ivory,
            disabledForegroundColor: Palette.ivory.withValues(alpha: .6),
            shadowColor: Colors.transparent,
            shape: RoundedRectangleBorder(borderRadius: radius),
          ),
        ),
      ),
    );

    final playAgainButton = SizedBox(
      width: buttonWidth,
      height: buttonHeight,
      child: DecoratedBox(
        decoration: BoxDecoration(
          borderRadius: radius,
          gradient: const LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Color(0xFF27C987),
              Color(0xFF08764F),
              Color(0xFF04583F),
            ],
          ),
          border: Border.all(
            color: const Color(0xFFFFE6A0),
            width: 1.8,
          ),
          boxShadow: const [
            BoxShadow(
              color: Color(0x8858E5A5),
              blurRadius: 18,
              spreadRadius: 1,
            ),
            BoxShadow(
              color: Colors.black54,
              blurRadius: 12,
              offset: Offset(0, 5),
            ),
          ],
        ),
        child: ElevatedButton.icon(
          onPressed: (!playAgainEnabled || isBusy) ? null : onPlayAgain,
          icon: isBusy
              ? const SizedBox(
                  width: 16,
                  height: 16,
                  child: CircularProgressIndicator(
                    strokeWidth: 2.2,
                    valueColor: AlwaysStoppedAnimation<Color>(
                      Color(0xFFFFF1C9),
                    ),
                  ),
                )
              : const Icon(
                  Icons.play_arrow_rounded,
                  size: 24,
                  color: Palette.paleGold,
                ),
          label: Text(
            isBusy ? 'STARTING...' : 'PLAY AGAIN',
            style: const TextStyle(
              fontFamily: 'Georgia',
              fontSize: 14,
              fontWeight: FontWeight.w900,
              letterSpacing: 1.5,
            ),
          ),
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.transparent,
            disabledBackgroundColor: Colors.transparent,
            foregroundColor: const Color(0xFFFFF1C9),
            disabledForegroundColor: const Color(0xFFFFF1C9),
            shadowColor: Colors.transparent,
            shape: RoundedRectangleBorder(borderRadius: radius),
          ),
        ),
      ),
    );

    if (narrow) {
      return Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          playAgainButton,
          const SizedBox(height: 10),
          returnButton,
        ],
      );
    }

    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        returnButton,
        const SizedBox(width: 24),
        playAgainButton,
      ],
    );
  }
}
