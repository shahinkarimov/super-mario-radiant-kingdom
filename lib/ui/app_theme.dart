import 'package:flutter/material.dart';

class AppColors {
  static const Color marioRed = Color(0xFFFF1E38);
  static const Color marioBlue = Color(0xFF1D65FF);
  static const Color coinGold = Color(0xFFFFD60A);
  static const Color emerald = Color(0xFF28E04A);
  static const Color cyanNeon = Color(0xFF00F5D4);
  static const Color berryPink = Color(0xFFFF4D8D);
  static const Color deepNight = Color(0xFF120C36);
  static const Color cardSurface = Color(0xFF1E1752);
}

class ArcadeButton extends StatelessWidget {
  final String label;
  final IconData? icon;
  final List<Color> gradient;
  final VoidCallback onPressed;
  final double height;
  final double fontSize;

  const ArcadeButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.gradient = const [Color(0xFFFF2A54), Color(0xFFFF7B00)],
    this.height = 52,
    this.fontSize = 16,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onPressed,
        borderRadius: BorderRadius.circular(16),
        child: Ink(
          height: height,
          padding: const EdgeInsets.symmetric(horizontal: 22),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: gradient,
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: Colors.white.withValues(alpha: 0.45),
              width: 2,
            ),
            boxShadow: [
              BoxShadow(
                color: gradient.first.withValues(alpha: 0.45),
                blurRadius: 14,
                offset: const Offset(0, 6),
              ),
            ],
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (icon != null) ...[
                Icon(icon, color: Colors.white, size: fontSize + 4),
                const SizedBox(width: 10),
              ],
              Flexible(
                child: Text(
                  label,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: fontSize,
                    fontWeight: FontWeight.w900,
                    letterSpacing: 0.6,
                    shadows: const [
                      Shadow(
                        color: Colors.black38,
                        offset: Offset(0, 2),
                        blurRadius: 3,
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
