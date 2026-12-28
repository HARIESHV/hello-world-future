import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:lottie/lottie.dart';
import '../theme/app_colors.dart';

/// Animated glassmorphism popup shown when SAY HELLO is pressed.
/// Dismissed by tapping anywhere outside the card (no second button).
class HelloPopup extends StatelessWidget {
  final Animation<double> animation;
  final VoidCallback onDismiss;
  final String message;

  const HelloPopup({
    super.key,
    required this.animation,
    required this.onDismiss,
    required this.message,
  });

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: animation,
      builder: (context, _) {
        final t = Curves.easeOutCubic.transform(animation.value);
        final backT = Curves.easeOut.transform(
          (animation.value / 0.65).clamp(0, 1).toDouble(),
        );
        return GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: onDismiss,
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 12 * backT, sigmaY: 12 * backT),
            child: Container(
              color: AppColors.background.withOpacity(0.68 * backT),
              alignment: Alignment.center,
              padding: const EdgeInsets.symmetric(horizontal: 26),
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
                      child: _buildCard(),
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

  Widget _buildCard() {
    return Container(
      width: double.infinity,
      constraints: const BoxConstraints(maxWidth: 420),
      padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 40),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(30),
        gradient: const LinearGradient(
          colors: <Color>[
            Color(0xC40E1A2C),
            Color(0xC0140E2C),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        border: Border.all(
          color: AppColors.cyan.withOpacity(0.48),
          width: 1.3,
        ),
        boxShadow: <BoxShadow>[
          BoxShadow(color: AppColors.cyan.withOpacity(0.26), blurRadius: 58),
          BoxShadow(color: AppColors.purple.withOpacity(0.24), blurRadius: 100),
          BoxShadow(
            color: Colors.black.withOpacity(0.62),
            blurRadius: 70,
            offset: const Offset(0, 22),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          SizedBox(
            width: 132,
            height: 132,
            child: Lottie.asset(
              'assets/lottie/hello_glow.json',
              fit: BoxFit.contain,
              repeat: true,
            ),
          ),
          const SizedBox(height: 12),
          ShaderMask(
            blendMode: BlendMode.srcIn,
            shaderCallback: (bounds) => const LinearGradient(
              colors: AppColors.popupGradient,
              begin: Alignment.centerLeft,
              end: Alignment.centerRight,
            ).createShader(bounds),
            child: Text(
              message,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontFamily: 'Orbitron',
                fontSize: 22,
                fontWeight: FontWeight.w700,
                height: 1.45,
              ),
            ),
          ),
          const SizedBox(height: 22),
          const Text(
            'TAP ANYWHERE TO CLOSE',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontFamily: 'SpaceGrotesk',
              fontSize: 10,
              fontWeight: FontWeight.w500,
              letterSpacing: 2.4,
              color: Color(0x8FC4E0F2),
            ),
          ),
        ],
      ),
    );
  }
}
