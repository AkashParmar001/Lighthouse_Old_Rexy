import '../story.dart';

import 'dart:ui';

import 'package:qr_flutter/qr_flutter.dart';
import 'package:material_ui/material_ui.dart';
import 'package:google_fonts/google_fonts.dart';

void main() => runApp(const TorchTogetherApp());

class TorchTogetherApp extends StatelessWidget {
  const TorchTogetherApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Torch Together',
      theme: ThemeData(
        brightness: Brightness.dark,
        scaffoldBackgroundColor: const Color(0xFF031A20),
        useMaterial3: true,
      ),
      home: const HostLobby(),
    );
  }
}

class Palette {
  static const ivory = Color(0xFFF7F0DE);
  static const gold = Color(0xFFD9B45F);
  static const paleGold = Color(0xFFFFE6A0);
  static const deep = Color(0xFF031A20);
  static const teal = Color(0xFF07505A);
  static const green = Color(0xFF087B58);
  static const brightGreen = Color(0xFF19B878);
}

class HostLobby extends StatelessWidget {
  const HostLobby({
    super.key,
    this.code = 'TIDE-2048',
    this.players = const ['CaptainNova'],
    this.start,
    this.status,
    this.joinUrl,
  });
  final String code;
  final List<String> players;
  final VoidCallback? start;
  final String? status, joinUrl;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: LayoutBuilder(
        builder: (context, screen) {
          final compact = screen.maxWidth < 850;
          final short = screen.maxHeight < 690;
          final side = compact ? 18.0 : 34.0;

          return Stack(
            fit: StackFit.expand,
            children: [
              Image.asset(
                'assets/images/underwater_city.png',
                fit: BoxFit.cover,
                errorBuilder: (_, _, _) => const DecorFallback(),
              ),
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
                child: Padding(
                  padding: EdgeInsets.fromLTRB(side, short ? 7 : 13, side, 62),
                  child: Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 1120),
                      child: Column(
                        children: [
                          const TopBar(),
                          SizedBox(height: short ? 4 : 12),
                          HeroTitle(compact: compact, short: short),
                          SizedBox(height: short ? 7 : 15),
                          Expanded(
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                Expanded(
                                  child: JoinPanel(
                                    code: code,
                                    joinUrl: joinUrl,
                                    compact: compact,
                                    short: short,
                                  ),
                                ),
                                SizedBox(width: compact ? 12 : 20),
                                Expanded(
                                  child: ExplorersPanel(
                                    joinedPlayers: players,
                                    short: short,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          SizedBox(height: short ? 6 : 12),
                          StartArea(
                            start: start,
                            status: status,
                            compact: compact,
                            short: short,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
              const Positioned(bottom: 10, right: 28, child: JournalButton()),
              if (joinUrl == null)
                Positioned(
                  left: side,
                  bottom: 13,
                  child: const BackButtonPanel(),
                ),
            ],
          );
        },
      ),
    );
  }
}

class DecorFallback extends StatelessWidget {
  const DecorFallback({super.key});

  @override
  Widget build(BuildContext context) => const DecoratedBox(
    decoration: BoxDecoration(
      gradient: LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [Color(0xFF08746D), Color(0xFF03191F)],
      ),
    ),
  );
}

class TopBar extends StatelessWidget {
  const TopBar({super.key});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        SizedBox(
          width: 310,
          height: 88,
          child: Image.asset(
            'assets/images/torch_together_logo.png',
            fit: BoxFit.contain,
            alignment: Alignment.centerLeft,
            errorBuilder: (_, _, _) => Text(
              'TORCH TOGETHER',
              style: GoogleFonts.montserrat(
                color: Palette.paleGold,
                fontSize: 19,
                fontWeight: FontWeight.w800,
                letterSpacing: 2.5,
              ),
            ),
          ),
        ),

        Container(
          padding: const EdgeInsets.symmetric(horizontal: 17, vertical: 9),
          decoration: BoxDecoration(
            color: const Color(0xD9082025),
            borderRadius: BorderRadius.circular(28),
            border: Border.all(color: Palette.paleGold.withValues(alpha: .35)),
          ),
          child: const Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.circle, color: Palette.brightGreen, size: 10),
              SizedBox(width: 9),
              Text(
                'HOST LOBBY',
                style: TextStyle(
                  color: Palette.ivory,
                  fontSize: 13,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 1,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class HeroTitle extends StatelessWidget {
  final bool compact;
  final bool short;

  const HeroTitle({super.key, required this.compact, required this.short});

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        ShaderMask(
          shaderCallback: (bounds) => const LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFFFFF2C9), Color(0xFFE8C477), Color(0xFFC18B3D)],
          ).createShader(bounds),
          child: Text(
            'THE LOST MINUTE',
            textAlign: TextAlign.center,
            style: GoogleFonts.cormorantGaramond(
              color: Colors.white,
              fontWeight: FontWeight.w700,
              fontSize: short
                  ? 31
                  : compact
                  ? 37
                  : 48,
              letterSpacing: compact ? 1.2 : 2.2,
              height: 1,
              shadows: const [
                Shadow(
                  color: Colors.black,
                  blurRadius: 16,
                  offset: Offset(0, 3),
                ),
              ],
            ),
          ),
        ),
        SizedBox(height: short ? 3 : 6),
        Text(
          'Luma rises for 90 seconds. Find five relics and bring Inez home.',
          textAlign: TextAlign.center,
          style: GoogleFonts.montserrat(
            color: Palette.ivory,
            fontSize: short
                ? 10
                : compact
                ? 11
                : 13,
            fontWeight: FontWeight.w500,
            letterSpacing: .5,
          ),
        ),
      ],
    );
  }
}

class JoinPanel extends StatelessWidget {
  final bool compact;
  final bool short;
  final String code;
  final String? joinUrl;
  const JoinPanel({
    super.key,
    required this.code,
    required this.joinUrl,
    required this.compact,
    required this.short,
  });

  @override
  Widget build(BuildContext context) {
    return GlassPanel(
      child: LayoutBuilder(
        builder: (context, box) {
          final qrSize = (box.maxHeight * .53).clamp(112.0, 205.0).toDouble();
          return Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Text(
                'JOIN THE EXPEDITION',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: Palette.paleGold,
                  fontFamily: 'Georgia',
                  fontSize: 17,
                  fontWeight: FontWeight.w900,
                  letterSpacing: 1.4,
                ),
              ),
              SizedBox(height: short ? 5 : 9),
              const Text(
                'ROOM CODE',
                style: TextStyle(
                  color: Palette.gold,
                  fontFamily: 'Arial',
                  fontSize: 12,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 2,
                ),
              ),
              const SizedBox(height: 4),
              FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  code,
                  style: TextStyle(
                    color: Palette.ivory,
                    fontFamily: 'Arial',
                    fontSize: compact ? 25 : 31,
                    fontWeight: FontWeight.w900,
                    letterSpacing: 3,
                  ),
                ),
              ),
              SizedBox(height: short ? 6 : 10),
              if (joinUrl == null)
                QrArtwork(size: qrSize)
              else
                QrImageView(
                  data: joinUrl!,
                  size: qrSize,
                  backgroundColor: Colors.white,
                  padding: EdgeInsets.all(qrSize * .115),
                ),
              SizedBox(height: short ? 5 : 9),
              const Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.phone_iphone_rounded,
                    color: Palette.paleGold,
                    size: 20,
                  ),
                  SizedBox(width: 8),
                  Text(
                    'SCAN TO JOIN',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: Palette.ivory,
                      fontFamily: 'Arial',
                      fontSize: 13,
                      fontWeight: FontWeight.w900,
                      letterSpacing: 1,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 3),
              Text(
                joinUrl ?? 'Open the link on your phone',
                style: TextStyle(
                  color: Palette.ivory.withValues(alpha: .82),
                  fontFamily: 'Arial',
                  fontSize: short ? 10 : 11,
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class QrArtwork extends StatelessWidget {
  final double size;
  const QrArtwork({super.key, required this.size});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: const Color(0xFFFFFDF4),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: Palette.paleGold, width: 2),
        boxShadow: const [
          BoxShadow(
            color: Colors.black54,
            blurRadius: 18,
            offset: Offset(0, 5),
          ),
          BoxShadow(color: Color(0x55F0D99C), blurRadius: 13, spreadRadius: 1),
        ],
      ),
      child: CustomPaint(painter: QrPatternPainter()),
    );
  }
}

// This is decorative QR-style artwork only, not a scannable QR code.
class QrPatternPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    const cells = 21;
    final cell = size.width / cells;
    final paint = Paint()..color = const Color(0xFF07191A);

    bool inFinder(int x, int y, int left, int top) {
      return x >= left && x < left + 7 && y >= top && y < top + 7;
    }

    bool finderPixel(int x, int y, int left, int top) {
      final dx = x - left;
      final dy = y - top;

      if (dx < 0 || dx > 6 || dy < 0 || dy > 6) {
        return false;
      }

      return dx == 0 ||
          dx == 6 ||
          dy == 0 ||
          dy == 6 ||
          (dx >= 2 && dx <= 4 && dy >= 2 && dy <= 4);
    }

    for (int y = 0; y < cells; y++) {
      for (int x = 0; x < cells; x++) {
        final finder =
            inFinder(x, y, 0, 0) ||
            inFinder(x, y, 14, 0) ||
            inFinder(x, y, 0, 14);

        final dark = finder
            ? finderPixel(x, y, 0, 0) ||
                  finderPixel(x, y, 14, 0) ||
                  finderPixel(x, y, 0, 14)
            : ((x * 7 + y * 11 + x * y * 3) % 9 < 4) || ((x + 2 * y) % 7 == 0);

        if (dark) {
          canvas.drawRect(
            Rect.fromLTWH(x * cell, y * cell, cell + 0.12, cell + 0.12),
            paint,
          );
        }
      }
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

// Explorer badge
class PlayerMedallion extends StatelessWidget {
  const PlayerMedallion({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 42,
      height: 42,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: const LinearGradient(
          colors: [Color(0xFFE7C778), Color(0xFF8E682B)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        border: Border.all(color: Palette.paleGold, width: 1.5),
        boxShadow: const [BoxShadow(color: Colors.black45, blurRadius: 8)],
      ),
      child: const Icon(
        Icons.workspace_premium_rounded,
        color: Color(0xFFFFF0C2),
        size: 27,
      ),
    );
  }
}

// Explorers panel
class ExplorersPanel extends StatelessWidget {
  final bool short;

  const ExplorersPanel({
    required this.joinedPlayers,
    super.key,
    required this.short,
  });

  final List<String> joinedPlayers;

  @override
  Widget build(BuildContext context) {
    final count = joinedPlayers.length;

    return GlassPanel(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              const Icon(
                Icons.groups_rounded,
                color: Palette.paleGold,
                size: 27,
              ),
              const SizedBox(width: 9),
              const Expanded(
                child: Text(
                  'EXPLORERS',
                  style: TextStyle(
                    color: Palette.paleGold,
                    fontFamily: 'Georgia',
                    fontSize: 17,
                    fontWeight: FontWeight.w900,
                    letterSpacing: 1.2,
                  ),
                ),
              ),
              Text(
                '($count / 12)',
                style: const TextStyle(
                  color: Palette.paleGold,
                  fontFamily: 'Georgia',
                  fontSize: 16,
                  fontWeight: FontWeight.w900,
                ),
              ),
            ],
          ),

          SizedBox(height: short ? 10 : 16),

          Expanded(
            child: ListView(
              children: joinedPlayers
                  .map(
                    (player) => Container(
                      height: short ? 51 : 62,
                      margin: const EdgeInsets.only(bottom: 8),
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      decoration: BoxDecoration(
                        color: const Color(0x663B6B5D),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: Palette.gold.withValues(alpha: 0.45),
                        ),
                      ),
                      child: Row(
                        children: [
                          const PlayerMedallion(),
                          const SizedBox(width: 12),

                          Expanded(
                            child: Text(
                              player,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                color: Palette.ivory,
                                fontFamily: 'Arial',
                                fontSize: 15,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ),

                          const Icon(
                            Icons.circle,
                            color: Palette.brightGreen,
                            size: 10,
                          ),
                          const SizedBox(width: 7),

                          const Text(
                            'JOINED',
                            style: TextStyle(
                              color: Palette.paleGold,
                              fontFamily: 'Arial',
                              fontSize: 10,
                              fontWeight: FontWeight.w900,
                              letterSpacing: 1,
                            ),
                          ),
                        ],
                      ),
                    ),
                  )
                  .toList(),
            ),
          ),

          Center(
            child: Text(
              count < 12
                  ? 'Waiting for more explorers...'
                  : 'The team is full!',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: Palette.ivory.withValues(alpha: 0.78),
                fontFamily: 'Arial',
                fontSize: short ? 11 : 13,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),

          SizedBox(height: short ? 7 : 12),
        ],
      ),
    );
  }
}

class GlassPanel extends StatelessWidget {
  final Widget child;

  const GlassPanel({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(22),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 8, sigmaY: 8),
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
          decoration: BoxDecoration(
            color: const Color(0x99062930),
            borderRadius: BorderRadius.circular(22),

            // Premium double-thickness golden border
            border: Border.all(color: const Color(0xFFE5C477), width: 2.8),

            // Translucent glass image
            image: const DecorationImage(
              image: AssetImage('assets/images/glass_background.png'),
              fit: BoxFit.cover,
              opacity: 0.22,
            ),

            // Soft golden glow and depth
            boxShadow: [
              BoxShadow(
                color: const Color(0xFFDDBB70).withValues(alpha: 0.25),
                blurRadius: 22,
                spreadRadius: 1,
              ),
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.28),
                blurRadius: 20,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          child: child,
        ),
      ),
    );
  }
}

class StartArea extends StatelessWidget {
  final bool compact;
  final bool short;
  final VoidCallback? start;
  final String? status;
  const StartArea({
    super.key,
    this.start,
    this.status,
    required this.compact,
    required this.short,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        SizedBox(
          width: compact ? 300 : 430,
          height: short ? 48 : 61,
          child: DecoratedBox(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(17),
              gradient: const LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Color(0xFF27C987),
                  Color(0xFF08764F),
                  Color(0xFF04583F),
                ],
              ),
              border: Border.all(color: const Color(0xFFFFE6A0), width: 1.8),
              boxShadow: const [
                BoxShadow(
                  color: Color(0x9958E5A5),
                  blurRadius: 19,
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
              onPressed: start,
              icon: Icon(
                Icons.local_fire_department_rounded,
                size: short ? 23 : 29,
              ),
              label: Text(
                'START EXPEDITION',
                style: TextStyle(
                  fontFamily: 'Georgia',
                  fontSize: short ? 16 : 19,
                  fontWeight: FontWeight.w900,
                  letterSpacing: 1.6,
                ),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.transparent,
                disabledBackgroundColor: Colors.transparent,
                foregroundColor: const Color(0xFFFFF1C9),
                disabledForegroundColor: const Color(0xFFFFF1C9),
                shadowColor: Colors.transparent,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(17),
                ),
              ),
            ),
          ),
        ),
        SizedBox(height: short ? 3 : 7),
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.info_outline_rounded,
              color: Palette.paleGold,
              size: 16,
            ),
            const SizedBox(width: 7),
            Text(
              status ?? 'At least 2 explorers are required to begin',
              style: TextStyle(
                color: Palette.ivory,
                fontFamily: 'Arial',
                fontSize: short ? 10 : 12,
                fontWeight: FontWeight.w700,
                shadows: const [Shadow(color: Colors.black, blurRadius: 7)],
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class BackButtonPanel extends StatelessWidget {
  const BackButtonPanel({super.key});

  @override
  Widget build(BuildContext context) {
    return OutlinedButton.icon(
      onPressed: () => Navigator.of(context).maybePop(),
      icon: const Icon(Icons.chevron_left_rounded, size: 25),
      label: const Text(
        'Back',
        style: TextStyle(
          fontFamily: 'Georgia',
          fontSize: 14,
          fontWeight: FontWeight.bold,
        ),
      ),
      style: OutlinedButton.styleFrom(
        foregroundColor: Palette.ivory,
        side: BorderSide(color: Palette.gold.withValues(alpha: .9), width: 1.3),
        backgroundColor: const Color(0xCC071B20),
        padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 8),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      ),
    );
  }
}
