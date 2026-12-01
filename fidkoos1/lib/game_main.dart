import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Geed Ka Bood',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF2E9D50),
          brightness: Brightness.light,
        ),
        useMaterial3: true,
      ),
      home: const TreeRunnerScreen(),
    );
  }
}

class TreeRunnerScreen extends StatefulWidget {
  const TreeRunnerScreen({super.key});

  @override
  State<TreeRunnerScreen> createState() => _TreeRunnerScreenState();
}

class _TreeRunnerScreenState extends State<TreeRunnerScreen> {
  Timer? _timer;
  bool _isPlaying = false;
  bool _isGameOver = false;
  bool _treePassed = false;
  int _score = 0;
  double _gameWidth = 0;
  double _treeX = 0;
  double _jumpHeight = 0;
  double _verticalVelocity = 0;

  static const _frameDuration = Duration(milliseconds: 16);
  static const _playerXFactor = 0.18;
  static const _playerWidth = 38.0;
  static const _treeWidth = 48.0;
  static const _treeHeight = 76.0;

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _startGame(double width) {
    _timer?.cancel();
    setState(() {
      _gameWidth = width;
      _score = 0;
      _treeX = width + 60;
      _jumpHeight = 0;
      _verticalVelocity = 0;
      _treePassed = false;
      _isGameOver = false;
      _isPlaying = true;
    });
    _timer = Timer.periodic(_frameDuration, (_) => _updateGame());
  }

  void _handleJump(double width) {
    if (!_isPlaying) {
      _startGame(width);
      return;
    }

    if (_jumpHeight <= 0) {
      setState(() {
        _verticalVelocity = 620;
      });
    }
  }

  void _updateGame() {
    if (!_isPlaying) return;

    const deltaTime = 0.016;
    final speed = 250 + math.min(_score * 12, 150);

    setState(() {
      _treeX -= speed * deltaTime;
      _verticalVelocity -= 1500 * deltaTime;
      _jumpHeight += _verticalVelocity * deltaTime;

      if (_jumpHeight <= 0) {
        _jumpHeight = 0;
        _verticalVelocity = 0;
      }

      final playerX = _gameWidth * _playerXFactor;
      final horizontalOverlap =
          _treeX < playerX + _playerWidth && _treeX + _treeWidth > playerX;
      if (horizontalOverlap && _jumpHeight < _treeHeight - 8) {
        _isPlaying = false;
        _isGameOver = true;
        _timer?.cancel();
        _timer = null;
        return;
      }

      if (!_treePassed && _treeX + _treeWidth < playerX) {
        _treePassed = true;
        _score++;
      }

      if (_treeX < -_treeWidth) {
        _treeX = _gameWidth + 100 + (_score % 3) * 55;
        _treePassed = false;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF155D3B),
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 14),
              child: Row(
                children: [
                  Container(
                    width: 48,
                    height: 48,
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.16),
                      borderRadius: BorderRadius.circular(15),
                    ),
                    child: const Icon(
                      Icons.park_rounded,
                      color: Colors.white,
                      size: 29,
                    ),
                  ),
                  const SizedBox(width: 12),
                  const Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'GEED KA BOOD',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 19,
                            fontWeight: FontWeight.w800,
                            letterSpacing: 1.1,
                          ),
                        ),
                        SizedBox(height: 2),
                        Text(
                          'Ka bood geedaha!',
                          style: TextStyle(
                            color: Color(0xFFD8F3DE),
                            fontSize: 13,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 15,
                      vertical: 9,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Row(
                      children: [
                        const Icon(
                          Icons.star_rounded,
                          color: Color(0xFFFFB300),
                          size: 20,
                        ),
                        const SizedBox(width: 5),
                        Text(
                          '$_score',
                          style: const TextStyle(
                            color: Color(0xFF155D3B),
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(14, 0, 14, 12),
                child: LayoutBuilder(
                  builder: (context, constraints) {
                    final width = constraints.maxWidth;

                    return ClipRRect(
                      borderRadius: BorderRadius.circular(28),
                      child: Stack(
                        fit: StackFit.expand,
                        children: [
                          GestureDetector(
                            behavior: HitTestBehavior.opaque,
                            onTap: () => _handleJump(width),
                            child: CustomPaint(
                              painter: RunnerGamePainter(
                                treeX: _treeX,
                                jumpHeight: _jumpHeight,
                                playerX: width * _playerXFactor,
                              ),
                            ),
                          ),
                          if (_isPlaying)
                            Positioned(
                              right: 18,
                              bottom: 18,
                              child: FloatingActionButton(
                                heroTag: 'jump',
                                tooltip: 'Bood',
                                onPressed: () => _handleJump(width),
                                backgroundColor: Colors.white,
                                foregroundColor: const Color(0xFF155D3B),
                                child: const Icon(Icons.arrow_upward_rounded),
                              ),
                            ),
                          if (!_isPlaying)
                            _GameOverlay(
                              isGameOver: _isGameOver,
                              score: _score,
                              onPlay: () => _startGame(width),
                            ),
                        ],
                      ),
                    );
                  },
                ),
              ),
            ),
            const Padding(
              padding: EdgeInsets.fromLTRB(20, 0, 20, 16),
              child: Text(
                'Taabo shaashadda ama badhanka boodka si aad uga booddo!',
                textAlign: TextAlign.center,
                style: TextStyle(color: Color(0xFFE2F2E6), fontSize: 13),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _GameOverlay extends StatelessWidget {
  const _GameOverlay({
    required this.isGameOver,
    required this.score,
    required this.onPlay,
  });

  final bool isGameOver;
  final int score;
  final VoidCallback onPlay;

  @override
  Widget build(BuildContext context) {
    return Container(
      color: const Color(0x990B2818),
      alignment: Alignment.center,
      child: Container(
        margin: const EdgeInsets.all(28),
        padding: const EdgeInsets.fromLTRB(24, 26, 24, 22),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(24),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              isGameOver ? Icons.replay_rounded : Icons.directions_run_rounded,
              color: const Color(0xFF238447),
              size: 42,
            ),
            const SizedBox(height: 12),
            Text(
              isGameOver ? 'Ciyaartu way dhammaatay!' : 'Diyaar ma u tahay?',
              style: const TextStyle(
                color: Color(0xFF173B27),
                fontSize: 24,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              isGameOver
                  ? 'Dhibcahaaga: $score'
                  : 'Ka bood geedaha oo sii wad orodka.',
              textAlign: TextAlign.center,
              style: const TextStyle(color: Color(0xFF617468), fontSize: 15),
            ),
            const SizedBox(height: 20),
            FilledButton.icon(
              onPressed: onPlay,
              icon: Icon(
                isGameOver ? Icons.refresh_rounded : Icons.play_arrow_rounded,
              ),
              label: Text(isGameOver ? 'Mar kale ciyaar' : 'Bilow ciyaarta'),
              style: FilledButton.styleFrom(
                backgroundColor: const Color(0xFF238447),
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(
                  horizontal: 24,
                  vertical: 14,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class RunnerGamePainter extends CustomPainter {
  const RunnerGamePainter({
    required this.treeX,
    required this.jumpHeight,
    required this.playerX,
  });

  final double treeX;
  final double jumpHeight;
  final double playerX;

  @override
  void paint(Canvas canvas, Size size) {
    final groundY = size.height * 0.79;
    final skyPaint = Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [Color(0xFF8ED7F5), Color(0xFFE1F6FF)],
      ).createShader(Offset.zero & Size(size.width, groundY));
    canvas.drawRect(Offset.zero & Size(size.width, groundY), skyPaint);

    canvas.drawCircle(
      Offset(size.width * 0.8, size.height * 0.16),
      27,
      Paint()..color = const Color(0xFFFFD66B),
    );
    _drawCloud(canvas, Offset(size.width * 0.19, size.height * 0.17), 1);
    _drawCloud(canvas, Offset(size.width * 0.56, size.height * 0.31), 0.72);

    final hills = Path()
      ..moveTo(0, groundY)
      ..quadraticBezierTo(
        size.width * 0.2,
        groundY - 65,
        size.width * 0.42,
        groundY,
      )
      ..quadraticBezierTo(size.width * 0.68, groundY - 90, size.width, groundY)
      ..lineTo(size.width, groundY)
      ..close();
    canvas.drawPath(hills, Paint()..color = const Color(0xFF9CD59A));

    final groundRect = Rect.fromLTWH(
      0,
      groundY,
      size.width,
      size.height - groundY,
    );
    canvas.drawRect(groundRect, Paint()..color = const Color(0xFF5EB55E));
    canvas.drawRect(
      Rect.fromLTWH(0, groundY, size.width, 8),
      Paint()..color = const Color(0xFF388E48),
    );
    canvas.drawRect(
      Rect.fromLTWH(0, groundY + 27, size.width, 3),
      Paint()..color = const Color(0xFF83CC75),
    );

    _drawTree(canvas, treeX, groundY);
    _drawRunner(canvas, playerX, groundY, jumpHeight);
  }

  void _drawCloud(Canvas canvas, Offset center, double scale) {
    final paint = Paint()..color = const Color(0xCCFFFFFF);
    canvas.drawCircle(center, 15 * scale, paint);
    canvas.drawCircle(
      center + Offset(16 * scale, -7 * scale),
      19 * scale,
      paint,
    );
    canvas.drawCircle(center + Offset(34 * scale, 0), 14 * scale, paint);
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(
          center.dx - 2 * scale,
          center.dy - 2 * scale,
          39 * scale,
          15 * scale,
        ),
        Radius.circular(8 * scale),
      ),
      paint,
    );
  }

  void _drawTree(Canvas canvas, double x, double groundY) {
    final trunk = Paint()..color = const Color(0xFF86502D);
    final leaves = Paint()..color = const Color(0xFF187A3C);
    final brightLeaves = Paint()..color = const Color(0xFF2FA34F);

    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(x + 18, groundY - 48, 14, 48),
        const Radius.circular(5),
      ),
      trunk,
    );
    canvas.drawCircle(Offset(x + 25, groundY - 63), 22, leaves);
    canvas.drawCircle(Offset(x + 12, groundY - 53), 15, brightLeaves);
    canvas.drawCircle(Offset(x + 38, groundY - 52), 15, brightLeaves);
    canvas.drawCircle(Offset(x + 25, groundY - 78), 15, brightLeaves);
  }

  void _drawRunner(Canvas canvas, double x, double groundY, double jumpHeight) {
    final shadowPaint = Paint()
      ..color = Colors.black.withValues(alpha: jumpHeight > 1 ? 0.12 : 0.2);
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(x + 20, groundY - 2),
        width: 40 + jumpHeight * 0.12,
        height: 9,
      ),
      shadowPaint,
    );

    final runnerGroundY = groundY - jumpHeight;
    final bodyTop = runnerGroundY - 38;
    final skinPaint = Paint()..color = const Color(0xFFFFC38A);
    final shirtPaint = Paint()..color = const Color(0xFFEF6C45);
    final pantsPaint = Paint()..color = const Color(0xFF244D88);
    final darkPaint = Paint()..color = const Color(0xFF273444);

    canvas.drawCircle(Offset(x + 21, bodyTop - 14), 10, skinPaint);
    canvas.drawArc(
      Rect.fromCenter(
        center: Offset(x + 21, bodyTop - 17),
        width: 21,
        height: 17,
      ),
      math.pi,
      math.pi,
      false,
      Paint()
        ..color = const Color(0xFF174E8A)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 6
        ..strokeCap = StrokeCap.round,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(x + 10, bodyTop - 3, 22, 23),
        const Radius.circular(7),
      ),
      shirtPaint,
    );

    final limbPaint = Paint()
      ..color = skinPaint.color
      ..strokeWidth = 5
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(
      Offset(x + 11, bodyTop + 3),
      Offset(x + 3, bodyTop + 15),
      limbPaint,
    );
    canvas.drawLine(
      Offset(x + 31, bodyTop + 3),
      Offset(x + 38, bodyTop - 6),
      limbPaint,
    );
    canvas.drawLine(
      Offset(x + 16, bodyTop + 18),
      Offset(x + 9, runnerGroundY - 5),
      Paint()
        ..color = pantsPaint.color
        ..strokeWidth = 6
        ..strokeCap = StrokeCap.round,
    );
    canvas.drawLine(
      Offset(x + 27, bodyTop + 18),
      Offset(x + 34, runnerGroundY - 5),
      Paint()
        ..color = pantsPaint.color
        ..strokeWidth = 6
        ..strokeCap = StrokeCap.round,
    );
    canvas.drawLine(
      Offset(x + 9, runnerGroundY - 5),
      Offset(x + 3, runnerGroundY - 3),
      Paint()
        ..color = darkPaint.color
        ..strokeWidth = 5
        ..strokeCap = StrokeCap.round,
    );
    canvas.drawLine(
      Offset(x + 34, runnerGroundY - 5),
      Offset(x + 40, runnerGroundY - 3),
      Paint()
        ..color = darkPaint.color
        ..strokeWidth = 5
        ..strokeCap = StrokeCap.round,
    );
  }

  @override
  bool shouldRepaint(covariant RunnerGamePainter oldDelegate) {
    return oldDelegate.treeX != treeX ||
        oldDelegate.jumpHeight != jumpHeight ||
        oldDelegate.playerX != playerX;
  }
}
