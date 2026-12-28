import 'dart:math' as math;
import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../scene/cosmic_painter.dart';
import '../theme/app_colors.dart';
import '../widgets/hello_popup.dart';

const String kHeroTitle = 'HELLO WORLD!';
const String kHeroSubtitle = 'Welcome to the World of Innovation.';
const String kPopupMessage = 'Hello! Have a Wonderful Day!';

/// The single screen of the Hello World 3D application.
class HelloWorldScreen extends StatefulWidget {
  const HelloWorldScreen({super.key});

  @override
  State<HelloWorldScreen> createState() => _HelloWorldScreenState();
}

class _HelloWorldScreenState extends State<HelloWorldScreen>
    with TickerProviderStateMixin {
  late final AnimationController _sceneClock;
  late final AnimationController _entrance;
  late final AnimationController _popup;

  double _yaw = 0;
  double _pitch = 0.1;
  double _velYaw = 0;
  double _velPitch = 0;
  double _pulse = 0;
  Offset? _lastPointer;
  bool _showPopup = false;

  @override
  void initState() {
    super.initState();
    _sceneClock = AnimationController(
      vsync: this,
      duration: const Duration(hours: 1),
    )..repeat();
    _entrance = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2200),
    )..forward();
    _popup = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 560),
    );
  }

  @override
  void dispose() {
    _sceneClock.dispose();
    _entrance.dispose();
    _popup.dispose();
    super.dispose();
  }

  double get _elapsedSeconds {
    final elapsed = _sceneClock.lastElapsedDuration;
    return elapsed == null ? 0 : elapsed.inMicroseconds / 1e6;
  }

  void _sayHello() {
    _pulse = 1.0;
    setState(() => _showPopup = true);
    _popup.forward(from: 0);
  }

  Future<void> _closePopup() async {
    await _popup.reverse();
    if (mounted) setState(() => _showPopup = false);
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.sizeOf(context);
    return Focus(
      autofocus: true,
      onKeyEvent: (node, event) {
        if (_showPopup &&
            event is KeyDownEvent &&
            event.logicalKey == LogicalKeyboardKey.escape) {
          _closePopup();
          return KeyEventResult.handled;
        }
        return KeyEventResult.ignored;
      },
      child: Scaffold(
        backgroundColor: AppColors.background,
        body: Stack(
          children: <Widget>[
            Positioned.fill(child: _buildCosmicScene()),
            SafeArea(
              child: Padding(
                padding: EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: size.height * 0.01,
                ),
                child: Column(
                  children: <Widget>[
                    SizedBox(height: size.height * 0.045),
                    _buildHero(size),
                    const Spacer(),
                    _buildActionBar(size),
                    SizedBox(height: size.height * 0.055),
                  ],
                ),
              ),
            ),
            if (_showPopup)
              HelloPopup(
                animation: _popup,
                message: kPopupMessage,
                onDismiss: _closePopup,
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildCosmicScene() {
    return AnimatedBuilder(
      animation: _sceneClock,
      builder: (context, _) {
        if (_lastPointer == null) {
          _yaw += _velYaw;
          _pitch = (_pitch + _velPitch).clamp(-0.65, 0.65).toDouble();
          _velYaw *= 0.94;
          _velPitch *= 0.94;
        }
        _pulse *= 0.94;
        final entrance = Curves.easeOutBack.transform(
          (_entrance.value / 0.85).clamp(0, 1).toDouble(),
        );
        return GestureDetector(
          behavior: HitTestBehavior.opaque,
          onPanStart: (details) {
            _lastPointer = details.globalPosition;
            _velYaw = 0;
            _velPitch = 0;
          },
          onPanUpdate: (details) {
            final delta =
                details.globalPosition - (_lastPointer ?? details.globalPosition);
            _lastPointer = details.globalPosition;
            _yaw += delta.dx * 0.006;
            _pitch = (_pitch + delta.dy * 0.004).clamp(-0.65, 0.65).toDouble();
            _velYaw = delta.dx * 0.0009;
            _velPitch = delta.dy * 0.0006;
          },
          onPanEnd: (_) => _lastPointer = null,
          onPanCancel: () => _lastPointer = null,
          child: RepaintBoundary(
            child: CustomPaint(
              size: Size.infinite,
              painter: CosmicPainter(
                time: _elapsedSeconds,
                yaw: _yaw,
                pitch: _pitch,
                pulse: _pulse,
                entrance: entrance,
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildHero(Size size) {
    final fontSize = (size.width / 10.6).clamp(22.0, 54.0).toDouble();
    return AnimatedBuilder(
      animation: _entrance,
      builder: (context, _) {
        final subtitleT = Curves.easeOut.transform(
          const Interval(0.55, 0.95).transform(_entrance.value),
        );
        return Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Semantics(
              label: kHeroTitle,
              container: true,
              child: ExcludeSemantics(child: _buildGlowingTitle(fontSize)),
            ),
            const SizedBox(height: 14),
            Opacity(
              opacity: subtitleT,
              child: Transform.translate(
                offset: Offset(0, (1 - subtitleT) * 18),
                child: Text(
                  kHeroSubtitle,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontFamily: 'SpaceGrotesk',
                    fontSize: 14.5,
                    fontWeight: FontWeight.w300,
                    letterSpacing: 1.8,
                    color: Color(0xFFDDF5FF),
                    shadows: <Shadow>[
                      Shadow(color: AppColors.cyan, blurRadius: 16),
                    ],
                  ),
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildGlowingTitle(double fontSize) {
    return FittedBox(
      fit: BoxFit.scaleDown,
      child: Stack(
        alignment: Alignment.center,
        children: <Widget>[
          // Soft neon bloom behind the headline
          ImageFiltered(
            imageFilter: ImageFilter.blur(sigmaX: 16, sigmaY: 16),
            child: _buildLetters(
              fontSize: fontSize,
              color: AppColors.cyan.withOpacity(0.5),
            ),
          ),
          // Animated gradient headline
          ShaderMask(
            blendMode: BlendMode.srcIn,
            shaderCallback: (bounds) => const LinearGradient(
              colors: AppColors.titleGradient,
              begin: Alignment.centerLeft,
              end: Alignment.centerRight,
            ).createShader(bounds),
            child: _buildLetters(fontSize: fontSize, color: AppColors.white),
          ),
        ],
      ),
    );
  }

  Widget _buildLetters({required double fontSize, required Color color}) {
    final chars = kHeroTitle.split('');
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: List<Widget>.generate(chars.length, (index) {
        final char = chars[index];
        return AnimatedBuilder(
          animation: _entrance,
          builder: (context, _) {
            final start = 0.08 + index * 0.035;
            final progress = ((_entrance.value - start) / 0.34)
                .clamp(0.0, 1.0)
                .toDouble();
            final t = Curves.easeOutBack.transform(progress);
            final opacity = ((_entrance.value - start) / 0.2)
                .clamp(0.0, 1.0)
                .toDouble();
            return Opacity(
              opacity: opacity,
              child: Transform.translate(
                offset: Offset(0, (1 - t) * 44),
                child: Text(
                  char == ' ' ? '\u00A0' : char,
                  style: TextStyle(
                    fontFamily: 'Orbitron',
                    fontSize: fontSize,
                    fontWeight: FontWeight.w900,
                    letterSpacing: 1.4,
                    color: color,
                    shadows: <Shadow>[
                      Shadow(color: AppColors.cyan.withOpacity(0.65), blurRadius: 12),
                      Shadow(color: AppColors.purple.withOpacity(0.45), blurRadius: 24),
                    ],
                  ),
                ),
              ),
            );
          },
        );
      }),
    );
  }

  Widget _buildActionBar(Size size) {
    return AnimatedBuilder(
      animation: Listenable.merge(<Listenable>[_entrance, _sceneClock]),
      builder: (context, _) {
        final t = Curves.easeOutBack.transform(
          ((_entrance.value - 0.55) / 0.42).clamp(0, 1).toDouble(),
        );
        final opacity = ((_entrance.value - 0.55) / 0.25).clamp(0, 1).toDouble();
        final glow = 0.24 + 0.1 * math.sin(_elapsedSeconds * 2.2);

        return Opacity(
          opacity: opacity,
          child: Transform.translate(
            offset: Offset(0, (1 - t) * 36),
            child: Transform.scale(
              scale: 0.86 + t * 0.14,
              child: ClipRRect(
                borderRadius: BorderRadius.circular(999),
                child: BackdropFilter(
                  filter: ImageFilter.blur(sigmaX: 22, sigmaY: 22),
                  child: Container(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(999),
                      gradient: const LinearGradient(
                        colors: <Color>[
                          Color(0x3300E5FF),
                          Color(0x388B5CF6),
                        ],
                      ),
                      border: Border.all(
                        color: AppColors.cyan.withOpacity(0.6),
                        width: 1.4,
                      ),
                      boxShadow: <BoxShadow>[
                        BoxShadow(
                          color: AppColors.cyan.withOpacity(glow),
                          blurRadius: 34,
                        ),
                        BoxShadow(
                          color: AppColors.purple.withOpacity(0.22),
                          blurRadius: 56,
                        ),
                      ],
                    ),
                    child: FilledButton(
                      onPressed: _sayHello,
                      style: FilledButton.styleFrom(
                        backgroundColor: Colors.transparent,
                        disabledBackgroundColor: Colors.transparent,
                        foregroundColor: AppColors.white,
                        overlayColor: AppColors.cyan.withOpacity(0.16),
                        elevation: 0,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 36,
                          vertical: 18,
                        ),
                        shape: const StadiumBorder(),
                        textStyle: const TextStyle(
                          fontFamily: 'Orbitron',
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 3.2,
                        ),
                      ),
                      child: const Row(
                        mainAxisSize: MainAxisSize.min,
                        children: <Widget>[
                          Text('SAY HELLO'),
                          SizedBox(width: 12),
                          Icon(
                            Icons.arrow_forward_rounded,
                            size: 18,
                            color: AppColors.cyan,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
