import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'services/hello_service.dart';
import 'widgets/cosmic_scene.dart';

const kBgColor = Color(0xFF080B12);
const kCyanColor = Color(0xFF00E5FF);
const kPurpleColor = Color(0xFF8B5CF6);
const kWhiteColor = Color(0xFFFFFFFF);

const String kTitle = 'HELLO WORLD!';
const String kPopupMessage = 'Hello! Have a Wonderful Day!';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const HelloWorldApp());
}

class HelloWorldApp extends StatelessWidget {
  const HelloWorldApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'HELLO WORLD! — Welcome to the Future',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        scaffoldBackgroundColor: kBgColor,
        fontFamily: 'Space Grotesk',
        colorScheme: const ColorScheme.dark(
          primary: kCyanColor,
          secondary: kPurpleColor,
          surface: kBgColor,
        ),
      ),
      home: const HelloWorldScreen(),
    );
  }
}

/// The one and only screen of the application.
class HelloWorldScreen extends StatefulWidget {
  const HelloWorldScreen({super.key});

  @override
  State<HelloWorldScreen> createState() => _HelloWorldScreenState();
}

class _HelloWorldScreenState extends State<HelloWorldScreen>
    with TickerProviderStateMixin {
  final GlobalKey<CosmicSceneState> _sceneKey = GlobalKey<CosmicSceneState>();
  late final AnimationController _entrance;
  late final AnimationController _popup;
  bool _showPopup = false;
  String _apiMessage = 'Hello World!';

  @override
  void initState() {
    super.initState();
    _entrance = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1900),
    )..forward();
    _popup = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 520),
    );
    _loadApi();
  }

  @override
  void dispose() {
    _entrance.dispose();
    _popup.dispose();
    super.dispose();
  }

  Future<void> _loadApi() async {
    try {
      final message = await HelloService.fetchGreeting();
      if (mounted) setState(() => _apiMessage = message);
    } catch (error) {
      debugPrint('[app] Backend unavailable, using local fallback: $error');
    }
  }

  Future<void> _sayHello() async {
    _sceneKey.currentState?.triggerPulse();
    await _loadApi();
    if (!mounted) return;
    setState(() => _showPopup = true);
    _popup.forward(from: 0);
  }

  Future<void> _closePopup() async {
    await _popup.reverse();
    if (mounted) setState(() => _showPopup = false);
  }

  @override
  Widget build(BuildContext context) {
    return Focus(
      autofocus: true,
      onKeyEvent: (node, event) {
        if (_showPopup &&
            event.logicalKey == LogicalKeyboardKey.escape &&
            event is KeyDownEvent) {
          _closePopup();
          return KeyEventResult.handled;
        }
        return KeyEventResult.ignored;
      },
      child: Scaffold(
        backgroundColor: kBgColor,
        body: Stack(
          children: [
            CosmicScene(key: _sceneKey),
            SafeArea(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Column(
                  children: [
                    SizedBox(height: MediaQuery.sizeOf(context).height * 0.055),
                    _buildHero(),
                    const Spacer(),
                    _buildActionBar(),
                  ],
                ),
              ),
            ),
            if (_showPopup) _buildPopup(),
          ],
        ),
      ),
    );
  }

  Widget _buildHero() {
    return AnimatedBuilder(
      animation: _entrance,
      builder: (context, _) {
        final titleLetters = _buildLetters(glow: true);
        final eyebrowProgress = Curves.easeOut.transform(
          const Interval(0.0, 0.35).transform(_entrance.value),
        );
        final subtitleProgress = Curves.easeOut.transform(
          const Interval(0.45, 0.9).transform(_entrance.value),
        );
        return Column(
          children: [
            Opacity(
              opacity: eyebrowProgress,
              child: Transform.translate(
                offset: Offset(0, (1 - eyebrowProgress) * 18),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(999),
                    color: kCyanColor.withOpacity(0.06),
                    border: Border.all(color: kCyanColor.withOpacity(0.25)),
                    boxShadow: [
                      BoxShadow(
                        color: kCyanColor.withOpacity(0.14),
                        blurRadius: 22,
                      ),
                    ],
                  ),
                  child: const Text(
                    'FUTURE // 01',
                    style: TextStyle(
                      fontFamily: 'Orbitron',
                      fontSize: 10,
                      fontWeight: FontWeight.w600,
                      letterSpacing: 4.2,
                      color: kCyanColor,
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 14),
            SizedBox(
              width: double.infinity,
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: ShaderMask(
                  blendMode: BlendMode.srcIn,
                  shaderCallback: (bounds) => const LinearGradient(
                    colors: [kCyanColor, kWhiteColor, kPurpleColor],
                    begin: Alignment.centerLeft,
                    end: Alignment.centerRight,
                  ).createShader(bounds),
                  child: titleLetters,
                ),
              ),
            ),
            const SizedBox(height: 12),
            Opacity(
              opacity: subtitleProgress,
              child: Transform.translate(
                offset: Offset(0, (1 - subtitleProgress) * 20),
                child: const Text(
                  'Welcome to the Future.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w300,
                    letterSpacing: 4.2,
                    color: Color(0xFFE2F6FF),
                    shadows: [
                      Shadow(color: kCyanColor, blurRadius: 18),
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

  Widget _buildLetters({required bool glow}) {
    final chars = kTitle.split('');
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: List.generate(chars.length, (index) {
        final char = chars[index];
        return AnimatedBuilder(
          animation: _entrance,
          builder: (context, _) {
            final start = 0.12 + index * 0.032;
            final t = Curves.easeOutBack.transform(
              const Interval(0.0, 1.0).transform(
                ((_entrance.value - start) / 0.32).clamp(0.0, 1.0).toDouble(),
              ),
            );
            final opacity = ((_entrance.value - start) / 0.2).clamp(0.0, 1.0).toDouble();
            return Opacity(
              opacity: opacity,
              child: Transform.translate(
                offset: Offset(0, (1 - t) * 52),
                child: Text(
                  char == ' ' ? '\u00A0' : char,
                  style: TextStyle(
                    fontFamily: 'Orbitron',
                    fontSize: 54,
                    fontWeight: FontWeight.w900,
                    letterSpacing: 2.5,
                    color: Colors.white,
                    shadows: glow
                        ? [
                            const Shadow(color: kCyanColor, blurRadius: 18),
                            const Shadow(color: kPurpleColor, blurRadius: 30),
                          ]
                        : null,
                  ),
                ),
              ),
            );
          },
        );
      }),
    );
  }

  Widget _buildActionBar() {
    return AnimatedBuilder(
      animation: _entrance,
      builder: (context, _) {
        final t = Curves.easeOutBack.transform(
          ((_entrance.value - 0.55) / 0.4).clamp(0.0, 1.0).toDouble(),
        );
        return Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Opacity(
              opacity: ((_entrance.value - 0.55) / 0.25).clamp(0.0, 1.0).toDouble(),
              child: Transform.translate(
                offset: Offset(0, (1 - t) * 40),
                child: Transform.scale(
                  scale: 0.85 + t * 0.15,
                  child: _buildSayHelloButton(),
                ),
              ),
            ),
            const SizedBox(height: 14),
            Opacity(
              opacity: ((_entrance.value - 0.7) / 0.3).clamp(0.0, 1.0).toDouble(),
              child: const Text(
                'DRAG TO ROTATE THE WORLD',
                style: TextStyle(
                  fontSize: 10,
                  letterSpacing: 2.6,
                  color: Color(0x72BCDDE8),
                ),
              ),
            ),
            const SizedBox(height: 24),
          ],
        );
      },
    );
  }

  Widget _buildSayHelloButton() {
    return ClipRRect(
      borderRadius: BorderRadius.circular(999),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: _sayHello,
            borderRadius: BorderRadius.circular(999),
            splashColor: kCyanColor.withOpacity(0.18),
            highlightColor: kCyanColor.withOpacity(0.08),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 38, vertical: 17),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(999),
                gradient: LinearGradient(
                  colors: [
                    kCyanColor.withOpacity(0.16),
                    kPurpleColor.withOpacity(0.22),
                  ],
                ),
                border: Border.all(color: kCyanColor.withOpacity(0.55), width: 1.3),
                boxShadow: [
                  BoxShadow(color: kCyanColor.withOpacity(0.28), blurRadius: 32),
                  BoxShadow(color: kPurpleColor.withOpacity(0.18), blurRadius: 52),
                ],
              ),
              child: const Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    'SAY HELLO',
                    style: TextStyle(
                      fontFamily: 'Orbitron',
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 3,
                      color: kWhiteColor,
                    ),
                  ),
                  SizedBox(width: 12),
                  Icon(Icons.arrow_forward_rounded, size: 18, color: kCyanColor),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildPopup() {
    return AnimatedBuilder(
      animation: _popup,
      builder: (context, _) {
        final t = Curves.easeOut.transform(_popup.value);
        final backT = Curves.easeOut.transform(
          (_popup.value / 0.6).clamp(0.0, 1.0).toDouble(),
        );
        return GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: _closePopup,
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 10 * backT, sigmaY: 10 * backT),
            child: Container(
              color: kBgColor.withOpacity(0.66 * backT),
              alignment: Alignment.center,
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: GestureDetector(
                onTap: () {}, // consume taps on the card
                child: Transform.scale(
                  scale: 0.74 + t * 0.26,
                  child: Opacity(
                    opacity: t,
                    child: ImageFiltered(
                      imageFilter: ImageFilter.blur(
                        sigmaX: (1 - t) * 12,
                        sigmaY: (1 - t) * 12,
                      ),
                      child: _buildPopupCard(),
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

  Widget _buildPopupCard() {
    return Container(
      width: double.infinity,
      constraints: const BoxConstraints(maxWidth: 460),
      padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 42),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(26),
        gradient: const LinearGradient(
          colors: [
            Color(0xB30E1A2C),
            Color(0xAD140E2C),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        border: Border.all(color: kCyanColor.withOpacity(0.45), width: 1.2),
        boxShadow: [
          BoxShadow(color: kCyanColor.withOpacity(0.24), blurRadius: 60),
          BoxShadow(color: kPurpleColor.withOpacity(0.22), blurRadius: 110),
          BoxShadow(color: Colors.black.withOpacity(0.6), blurRadius: 80, offset: const Offset(0, 24)),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 62,
            height: 62,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(color: kCyanColor.withOpacity(0.6)),
              gradient: const RadialGradient(
                colors: [
                  Color(0x6600E5FF),
                  Color(0x22145CF6),
                ],
              ),
              boxShadow: [
                BoxShadow(color: kCyanColor.withOpacity(0.4), blurRadius: 26),
              ],
            ),
            child: const Center(
              child: CircleAvatar(
                radius: 11,
                backgroundColor: kCyanColor,
              ),
            ),
          ),
          const SizedBox(height: 24),
          ShaderMask(
            blendMode: BlendMode.srcIn,
            shaderCallback: (bounds) => const LinearGradient(
              colors: [kWhiteColor, kCyanColor, Color(0xFFC4B5FD)],
            ).createShader(bounds),
            child: const Text(
              kPopupMessage,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontFamily: 'Orbitron',
                fontSize: 23,
                fontWeight: FontWeight.w700,
                height: 1.4,
              ),
            ),
          ),
          const SizedBox(height: 20),
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 7,
                height: 7,
                decoration: const BoxDecoration(
                  shape: BoxShape.circle,
                  color: kCyanColor,
                  boxShadow: [BoxShadow(color: kCyanColor, blurRadius: 10)],
                ),
              ),
              const SizedBox(width: 8),
              Text(
                'GET /api/hello · "$_apiMessage"',
                style: TextStyle(
                  fontFamily: 'monospace',
                  fontSize: 11,
                  color: const Color(0xB8B4E6F5),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          const Text(
            'TAP ANYWHERE TO DISMISS',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 10,
              letterSpacing: 2.4,
              color: Color(0x61C8DCF0),
            ),
          ),
        ],
      ),
    );
  }
}
