import 'dart:async';
import 'dart:math';

import 'package:flutter/material.dart';

import 'models/pipe_pair.dart';

enum GameStatus { ready, playing, gameOver }

class FlappyGamePage extends StatefulWidget {
  const FlappyGamePage({
    super.key,
    required this.gameTitle,
    required this.playerName,
    required this.fullName,
    required this.studentId,
    required this.shortIntro,
    required this.aboutMe,
    required this.university,
    required this.profileImagePath,
  });

  final String gameTitle;
  final String playerName;
  final String fullName;
  final String studentId;
  final String shortIntro;
  final String aboutMe;
  final String university;
  final String profileImagePath;

  @override
  State<FlappyGamePage> createState() => _FlappyGamePageState();
}

class _FlappyGamePageState extends State<FlappyGamePage> {
  static const Duration _tickRate = Duration(milliseconds: 16);
  static const double _groundHeightFactor = 0.16;
  static const double _playerXFactor = 0.22;
  static const double _playerSizeFactor = 0.15;
  static const double _pipeWidthFactor = 0.20;
  static const double _pipeGapFactor = 0.30;
  static const double _pipeSpacingFactor = 0.58;
  static const double _gravity = 1.75;
  static const double _jumpStrength = -0.62;
  static const double _pipeSpeed = 0.42;
  static const double _initialPlayerY = 0.38;
  static const int _pipeCount = 3;

  final Random _random = Random();

  Timer? _gameTimer;
  GameStatus _status = GameStatus.ready;
  List<PipePair> _pipes = <PipePair>[];
  double _playerY = _initialPlayerY;
  double _velocity = 0;
  int _score = 0;
  int _bestScore = 0;

  @override
  void initState() {
    super.initState();
    _resetGameState();
  }

  @override
  void dispose() {
    _gameTimer?.cancel();
    super.dispose();
  }

  void _resetGame() {
    setState(_resetGameState);
  }

  void _resetGameState() {
    _gameTimer?.cancel();
    _status = GameStatus.ready;
    _playerY = _initialPlayerY;
    _velocity = 0;
    _score = 0;
    _pipes = List<PipePair>.generate(
      _pipeCount,
      (int index) => PipePair(
        x: 1.0 + (index * _pipeSpacingFactor),
        gapCenterY: _nextGapCenter(),
      ),
    );
  }

  void _handleTap() {
    if (_status == GameStatus.gameOver) {
      return;
    }

    if (_status == GameStatus.ready) {
      _startGame();
    }

    setState(() {
      _velocity = _jumpStrength;
    });
  }

  void _startGame() {
    _status = GameStatus.playing;
    _gameTimer?.cancel();
    _gameTimer = Timer.periodic(_tickRate, (_) => _updateGame());
  }

  void _updateGame() {
    if (!mounted || _status != GameStatus.playing) {
      return;
    }

    final double dt = _tickRate.inMilliseconds / 1000;
    bool hasCollision = false;

    setState(() {
      _velocity += _gravity * dt;
      _playerY += _velocity * dt;

      double furthestPipeX = _pipes.map((PipePair pipe) => pipe.x).reduce(max);

      for (final PipePair pipe in _pipes) {
        pipe.x -= _pipeSpeed * dt;

        if (!pipe.hasScored && pipe.x + _pipeWidthFactor < _playerXFactor) {
          pipe.hasScored = true;
          _score += 1;
          _bestScore = max(_bestScore, _score);
        }

        if (pipe.x + _pipeWidthFactor < -0.05) {
          pipe
            ..x = furthestPipeX + _pipeSpacingFactor
            ..gapCenterY = _nextGapCenter()
            ..hasScored = false;
          furthestPipeX = pipe.x;
        }
      }

      hasCollision = _hasCollision(MediaQuery.sizeOf(context));
      if (hasCollision) {
        _status = GameStatus.gameOver;
      }
    });

    if (hasCollision) {
      _gameTimer?.cancel();
    }
  }

  double _nextGapCenter() {
    return 0.26 + (_random.nextDouble() * 0.40);
  }

  bool _hasCollision(Size size) {
    final double groundHeight = size.height * _groundHeightFactor;
    final double playableHeight = size.height - groundHeight;
    final double playerSize = size.width * _playerSizeFactor;
    final double playerLeft = size.width * _playerXFactor;
    final double playerTop = playableHeight * _playerY;
    final Rect playerRect = Rect.fromLTWH(
      playerLeft + (playerSize * 0.15),
      playerTop + (playerSize * 0.15),
      playerSize * 0.70,
      playerSize * 0.70,
    );

    if (playerTop <= 0 || playerTop + playerSize >= playableHeight) {
      return true;
    }

    final double pipeWidth = size.width * _pipeWidthFactor;
    final double gapHeight = playableHeight * _pipeGapFactor;

    for (final PipePair pipe in _pipes) {
      final double pipeLeft = size.width * pipe.x;
      final double gapTop =
          (playableHeight * pipe.gapCenterY) - (gapHeight / 2);
      final double gapBottom = gapTop + gapHeight;

      final Rect topPipeRect = Rect.fromLTWH(pipeLeft, 0, pipeWidth, gapTop);
      final Rect bottomPipeRect = Rect.fromLTWH(
        pipeLeft,
        gapBottom,
        pipeWidth,
        playableHeight - gapBottom,
      );

      if (playerRect.overlaps(topPipeRect) ||
          playerRect.overlaps(bottomPipeRect)) {
        return true;
      }
    }

    return false;
  }

  String get _playerInitials {
    final List<String> parts = widget.playerName
        .split(' ')
        .where((String part) => part.isNotEmpty)
        .toList();

    if (parts.isEmpty) {
      return '?';
    }

    return parts.take(2).map((String part) => part.substring(0, 1)).join();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: _status == GameStatus.gameOver ? null : _handleTap,
        child: LayoutBuilder(
          builder: (BuildContext context, BoxConstraints constraints) {
            final Size size = constraints.biggest;
            final double groundHeight = size.height * _groundHeightFactor;
            final double playableHeight = size.height - groundHeight;
            final double playerSize = size.width * _playerSizeFactor;
            final double playerLeft = size.width * _playerXFactor;
            final double playerTop = playableHeight * _playerY;
            final double playerAngle = (_velocity * 0.9)
                .clamp(-0.55, 0.55)
                .toDouble();

            return Stack(
              children: <Widget>[
                Positioned.fill(
                  child: DecoratedBox(
                    decoration: const BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: <Color>[Color(0xFF8EDBFF), Color(0xFFCBEFFF)],
                      ),
                    ),
                  ),
                ),
                for (final PipePair pipe in _pipes)
                  ..._buildPipeWidgets(size, playableHeight, pipe),
                Positioned(
                  left: playerLeft,
                  top: playerTop,
                  child: Transform.rotate(
                    angle: playerAngle,
                    child: _ProfileSprite(
                      size: playerSize,
                      imagePath: widget.profileImagePath,
                      initials: _playerInitials,
                    ),
                  ),
                ),
                Positioned(
                  left: 0,
                  right: 0,
                  bottom: 0,
                  height: groundHeight,
                  child: DecoratedBox(
                    decoration: const BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: <Color>[Color(0xFFE7CF79), Color(0xFFC99C4B)],
                      ),
                      border: Border(
                        top: BorderSide(color: Color(0xFF7B5E29), width: 5),
                      ),
                    ),
                  ),
                ),
                Positioned(
                  top: 0,
                  left: 0,
                  right: 0,
                  child: SafeArea(
                    bottom: false,
                    child: Padding(
                      padding: const EdgeInsets.only(top: 12),
                      child: Center(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: <Widget>[
                            Text(
                              widget.gameTitle,
                              style: Theme.of(context).textTheme.titleMedium
                                  ?.copyWith(
                                    color: Colors.white,
                                    fontWeight: FontWeight.w800,
                                    shadows: const <Shadow>[
                                      Shadow(
                                        blurRadius: 10,
                                        color: Colors.black26,
                                      ),
                                    ],
                                  ),
                            ),
                            const SizedBox(height: 8),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 20,
                                vertical: 10,
                              ),
                              decoration: BoxDecoration(
                                color: Colors.black.withValues(alpha: 0.18),
                                borderRadius: BorderRadius.circular(999),
                              ),
                              child: Column(
                                children: <Widget>[
                                  const Text(
                                    'Score',
                                    style: TextStyle(
                                      color: Colors.white70,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                  Text(
                                    '$_score',
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 28,
                                      fontWeight: FontWeight.w900,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
                if (_status == GameStatus.ready)
                  Center(
                    child: _GameMessageCard(
                      title: widget.gameTitle,
                      subtitle: 'Play as ${widget.playerName}',
                      description:
                          '${widget.fullName}\n${widget.studentId} • ${widget.university}\n${widget.shortIntro}',
                      footer:
                          'Tap anywhere to start.\nAvoid the pipes and keep your score climbing.',
                      imagePath: widget.profileImagePath,
                      initials: _playerInitials,
                    ),
                  ),
                if (_status == GameStatus.gameOver)
                  Center(
                    child: _GameMessageCard(
                      title: 'Game Over',
                      subtitle: 'Nice try, ${widget.playerName}',
                      description:
                          'Score: $_score\nBest: $_bestScore\n${widget.aboutMe}',
                      footer: 'Press restart to play another round.',
                      imagePath: widget.profileImagePath,
                      initials: _playerInitials,
                      actionLabel: 'Restart',
                      onActionPressed: _resetGame,
                    ),
                  ),
              ],
            );
          },
        ),
      ),
    );
  }

  List<Widget> _buildPipeWidgets(
    Size size,
    double playableHeight,
    PipePair pipe,
  ) {
    final double pipeWidth = size.width * _pipeWidthFactor;
    final double gapHeight = playableHeight * _pipeGapFactor;
    final double pipeLeft = size.width * pipe.x;
    final double gapTop = (playableHeight * pipe.gapCenterY) - (gapHeight / 2);
    final double gapBottom = gapTop + gapHeight;

    return <Widget>[
      Positioned(
        left: pipeLeft,
        top: 0,
        width: pipeWidth,
        height: gapTop,
        child: const _PipeSegment(bottomCap: true),
      ),
      Positioned(
        left: pipeLeft,
        top: gapBottom,
        width: pipeWidth,
        height: playableHeight - gapBottom,
        child: const _PipeSegment(bottomCap: false),
      ),
    ];
  }
}

class _PipeSegment extends StatelessWidget {
  const _PipeSegment({required this.bottomCap});

  final bool bottomCap;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: <Widget>[
        if (!bottomCap) _buildCap(),
        Expanded(
          child: Container(
            margin: const EdgeInsets.symmetric(horizontal: 6),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                begin: Alignment.centerLeft,
                end: Alignment.centerRight,
                colors: <Color>[
                  Color(0xFF3F8F2D),
                  Color(0xFF72D24F),
                  Color(0xFF3C922D),
                ],
              ),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: const Color(0xFF2D5E20), width: 2),
            ),
          ),
        ),
        if (bottomCap) _buildCap(),
      ],
    );
  }

  Widget _buildCap() {
    return Container(
      height: 16,
      margin: const EdgeInsets.only(top: 2, bottom: 2),
      decoration: BoxDecoration(
        color: const Color(0xFF63BE44),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFF2D5E20), width: 2),
      ),
    );
  }
}

class _ProfileSprite extends StatelessWidget {
  const _ProfileSprite({
    required this.size,
    required this.imagePath,
    required this.initials,
  });

  final double size;
  final String imagePath;
  final String initials;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(color: Colors.white, width: 3),
        boxShadow: const <BoxShadow>[
          BoxShadow(
            color: Colors.black26,
            blurRadius: 14,
            offset: Offset(0, 8),
          ),
        ],
      ),
      child: ClipOval(
        clipBehavior: Clip.antiAlias,
        child: Image.asset(
          imagePath,
          fit: BoxFit.cover,
          alignment: Alignment.topCenter,
          filterQuality: FilterQuality.medium,
          errorBuilder:
              (BuildContext context, Object error, StackTrace? stackTrace) {
                return _FallbackAvatar(initials: initials);
              },
        ),
      ),
    );
  }
}

class _FallbackAvatar extends StatelessWidget {
  const _FallbackAvatar({required this.initials});

  final String initials;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: <Color>[Color(0xFFF6C85E), Color(0xFFE98C35)],
        ),
      ),
      child: Center(
        child: Text(
          initials,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 24,
            fontWeight: FontWeight.w900,
          ),
        ),
      ),
    );
  }
}

class _GameMessageCard extends StatelessWidget {
  const _GameMessageCard({
    required this.title,
    required this.subtitle,
    required this.description,
    required this.footer,
    required this.imagePath,
    required this.initials,
    this.actionLabel,
    this.onActionPressed,
  });

  final String title;
  final String subtitle;
  final String description;
  final String footer;
  final String imagePath;
  final String initials;
  final String? actionLabel;
  final VoidCallback? onActionPressed;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: min(MediaQuery.sizeOf(context).width * 0.84, 340),
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 28),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.94),
        borderRadius: BorderRadius.circular(28),
        boxShadow: const <BoxShadow>[
          BoxShadow(
            color: Colors.black26,
            blurRadius: 30,
            offset: Offset(0, 14),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          _ProfileSprite(size: 88, imagePath: imagePath, initials: initials),
          const SizedBox(height: 16),
          Text(
            title,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
              fontWeight: FontWeight.w900,
              color: const Color(0xFF163B4D),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            subtitle,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w700,
              color: const Color(0xFF285C73),
            ),
          ),
          const SizedBox(height: 12),
          Text(
            description,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              height: 1.4,
              color: const Color(0xFF4D6472),
            ),
          ),
          const SizedBox(height: 16),
          Text(
            footer,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
              height: 1.5,
              color: const Color(0xFF567789),
            ),
          ),
          if (actionLabel != null && onActionPressed != null) ...<Widget>[
            const SizedBox(height: 20),
            SizedBox(
              width: double.infinity,
              child: FilledButton(
                onPressed: onActionPressed,
                style: FilledButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  backgroundColor: const Color(0xFF289A58),
                ),
                child: Text(actionLabel!),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
